package com.regnis.tinyc;

import com.regnis.tinyc.ast.*;

import java.io.*;
import java.nio.file.*;
import java.util.*;

import org.jetbrains.annotations.*;

/**
 * @author Thomas Singer
 */
public final class Parser {

	@NotNull
	public static Program parse(@NotNull String input, @NotNull Set<String> defines) {
		final Project project = new Project(defines);
		new IncludeHandler() {
			@Override
			public void parse(@NotNull String fileName, @NotNull Location location) {
				throw new RuntimeException("Includes are not supported");
			}

			@Override
			public void parse() {
				final Parser parser = new Parser(new LexerImpl(input), this, project);
				parser.parse();
			}
		}.parse();
		return project.createProgram();
	}

	@NotNull
	public static Program parse(@NotNull Path inputFile, @NotNull Set<String> defines) throws IOException {
		final Project project = new Project(defines);
		final FileIncludeHandler handler = new FileIncludeHandler(inputFile, null, project);
		try {
			handler.parse();
		}
		catch (UncheckedIOException e) {
			throw e.getCause();
		}
		return project.createProgram();
	}

	private final Lexer lexer;
	private final IncludeHandler includeHandler;
	private final Project project;

	private Token token;

	private Parser(@NotNull Lexer lexer, @NotNull IncludeHandler includeHandler, @NotNull Project project) {
		this.lexer = new IfDefPreprocessorLexer(lexer, new IfDefHandling(project.defines));
		this.includeHandler = includeHandler;
		this.project = project;

		consume();
	}

	@Override
	public String toString() {
		return token.toString();
	}

	public void parse() {
		while (token.type() != TokenType.EOF) {
			switch (token.type()) {
			case IDENTIFIER -> handleRootIdentifier();
			case TYPEDEF -> handleRootTypeDef();
			case HASH_INCLUDE -> handleRootInclude();
			case CONST -> handleRootConst();
			default -> throw new SyntaxException(Messages.expectedRootElement(), token.location());
			}
		}
	}

	private void handleRootIdentifier() {
		final Location location = token.location();
		final String type = token.text();
		consume(false);
		final String typeString = getTypeString(type);
		expectType(TokenType.IDENTIFIER, null);
		final String name = token.text();
		consume(false);
		if (isConsume(TokenType.L_PAREN)) {
			final List<Function.Parameter> args = new ArrayList<>();
			while (!isConsume(TokenType.R_PAREN)) {
				final Location argLocation = token.location();
				final String identifier = consumeIdentifier();
				final String argType = getTypeString(identifier);
				final String argName = consumeIdentifier();
				args.add(new Function.Parameter(argType, argName, argLocation));
				if (token.type() != TokenType.R_PAREN) {
					consume(TokenType.COMMA, true);
				}
			}

			if (isConsume(TokenType.ASM)) {
				final List<String> asmLines = getAsmLines();
				project.addFunction(Function.createAsmInstance(name, typeString, args, asmLines, location));
				return;
			}

			final List<Statement> statements = getStatements();
			project.addFunction(Function.createInstance(name, typeString, args, statements, location));
			return;
		}

		if (isConsume(TokenType.EQUAL)) {
			final Expression expression = getExpression();
			if (token.type() != TokenType.EOF) {
				consumeSemiOrLineBreak();
			}
			project.addGlobalVar(new StmtVarDeclaration(typeString, name, expression, location));
			return;
		}
		if (isConsume(TokenType.SEMI) || isConsume(TokenType.LINEBREAK) || token.type() == TokenType.EOF) {
			project.addGlobalVar(new StmtVarDeclaration(typeString, name, null, location));
			return;
		}
		if (isConsume(TokenType.L_BRACKET)) {
			final StmtArrayDeclaration array = getArrayDeclaration(typeString, name, location);
			if (token.type() != TokenType.EOF) {
				consumeSemiOrLineBreak();
			}
			project.addGlobalVar(array);
			return;
		}
		throw new SyntaxException(Messages.expectedRootElement(), location);
	}

	private void handleRootTypeDef() {
		final Location location = token.location();
		consume(TokenType.TYPEDEF, true);
		final String typeName = consumeIdentifier();
		consume(TokenType.STRUCT, true);
		consume(TokenType.L_PAREN, true);
		final List<TypeDef.Part> parts = new ArrayList<>();
		do {
			final Location partLocation = token.location();
			String partType = consumeIdentifier();
			partType = getTypeString(partType);
			final String partName = consumeIdentifier();
			parts.add(new TypeDef.Part(partName, partType, null, partLocation));
		}
		while (isConsume(TokenType.COMMA));
		consume(TokenType.R_PAREN, false);
		if (token.type() != TokenType.EOF) {
			consumeSemiOrLineBreak();
		}
		project.addTypeDef(new TypeDef(typeName, null, parts, location));
	}

	private void handleRootInclude() {
		final Location location = token.location();
		consume(false);
		expectType(TokenType.STRING, null);
		final String fileName = consumeText();
		includeHandler.parse(fileName, location);
	}

	private void handleRootConst() {
		consume(TokenType.CONST, true);
		final Location location = token.location();
		final String name = consumeIdentifier();
		final Expression prevExpr = project.getConstant(name);
		if (prevExpr != null) {
			throw new SyntaxException(Messages.constantAlreadyDefinedAt(name, prevExpr.location()), location);
		}
		consume(TokenType.EQUAL, true);
		final Expression expression = getExpression();
		consumeSemiOrLineBreak();
		final Expression resolvedExpression = resolveConstExpression(expression);
		project.setConst(name, resolvedExpression);
	}

	private Expression resolveConstExpression(Expression expression) {
		return switch (expression) {
			case ExprIntLiteral e -> e;
			case ExprBoolLiteral e -> e;
			case ExprVarAccess e -> resolveConstVar(e);
			case ExprUnary e -> resolveConstUnary(e);
			case ExprBinary e -> resolveConstBinary(e);
			case ExprCast e -> resolveConstCast(e);
			default -> throw new SyntaxException(Messages.expressionNotSupportedInConstant(), expression.location());
		};
	}

	@NotNull
	private Expression resolveConstVar(@NotNull ExprVarAccess access) {
		final String name = access.varName();
		final Expression result = project.getConstant(name);
		if (result == null) {
			throw new SyntaxException(Messages.unknownConstant(name), access.location());
		}
		return result;
	}

	@NotNull
	private Expression resolveConstUnary(@NotNull ExprUnary unary) {
		final Expression expr = resolveConstExpression(unary.expression());
		switch (unary.op()) {
		case Com -> {
			if (expr instanceof ExprIntLiteral literal) {
				return new ExprIntLiteral(~literal.value(), literal.location());
			}
		}
		case Neg -> {
			if (expr instanceof ExprIntLiteral literal) {
				return new ExprIntLiteral(-literal.value(), literal.location());
			}
		}
		case NotLog -> {
			if (expr instanceof ExprBoolLiteral literal) {
				return new ExprBoolLiteral(!literal.value(), literal.location());
			}
		}
		}
		throw new SyntaxException(Messages.expressionNotSupportedInConstant(), unary.location());
	}

	@NotNull
	private Expression resolveConstBinary(ExprBinary binary) {
		final Expression left = resolveConstExpression(binary.left());
		final Expression right = resolveConstExpression(binary.right());
		final Location location = binary.location();
		if (left instanceof ExprIntLiteral leftLit
		    && right instanceof ExprIntLiteral rightLit) {
			switch (binary.op()) {
			case Add -> {
				return new ExprIntLiteral(leftLit.value() + rightLit.value(), location);
			}
			case Sub -> {
				return new ExprIntLiteral(leftLit.value() - rightLit.value(), location);
			}
			case Multiply -> {
				return new ExprIntLiteral(leftLit.value() * rightLit.value(), location);
			}
			case Divide -> {
				final int leftValue = leftLit.value();
				final int rightValue = rightLit.value();
				if (rightValue == 0) {
					throw new SyntaxException(Messages.divisionByZero(), rightLit.location());
				}
				return new ExprIntLiteral(leftValue / rightValue, location);
			}
			case Mod -> {
				final int leftValue = leftLit.value();
				final int rightValue = rightLit.value();
				if (rightValue == 0) {
					throw new SyntaxException(Messages.divisionByZero(), rightLit.location());
				}
				return new ExprIntLiteral(leftValue % rightValue, location);
			}
			case And -> {
				return new ExprIntLiteral(leftLit.value() & rightLit.value(), location);
			}
			case Or -> {
				return new ExprIntLiteral(leftLit.value() | rightLit.value(), location);
			}
			case Xor -> {
				return new ExprIntLiteral(leftLit.value() ^ rightLit.value(), location);
			}
			case Lt -> {
				return new ExprBoolLiteral(leftLit.value() < rightLit.value(), location);
			}
			case LtEq -> {
				return new ExprBoolLiteral(leftLit.value() <= rightLit.value(), location);
			}
			case Equals -> {
				return new ExprBoolLiteral(leftLit.value() == rightLit.value(), location);
			}
			case NotEquals -> {
				return new ExprBoolLiteral(leftLit.value() != rightLit.value(), location);
			}
			case GtEq -> {
				return new ExprBoolLiteral(leftLit.value() >= rightLit.value(), location);
			}
			case Gt -> {
				return new ExprBoolLiteral(leftLit.value() > rightLit.value(), location);
			}
			}
		}
		else if (left instanceof ExprBoolLiteral leftLit
		         && right instanceof ExprBoolLiteral rightLit) {
			switch (binary.op()) {
			case And, AndLog -> {
				return new ExprBoolLiteral(leftLit.value() & rightLit.value(), location);
			}
			case Or, OrLog -> {
				return new ExprBoolLiteral(leftLit.value() | rightLit.value(), location);
			}
			case Xor -> {
				return new ExprBoolLiteral(leftLit.value() ^ rightLit.value(), location);
			}
			case Equals -> {
				return new ExprBoolLiteral(leftLit.value() == rightLit.value(), location);
			}
			case NotEquals -> {
				return new ExprBoolLiteral(leftLit.value() != rightLit.value(), location);
			}
			}
		}
		throw new SyntaxException(Messages.expressionNotSupportedInConstant(), location);
	}

	@NotNull
	private Expression resolveConstCast(ExprCast cast) {
		final String s = cast.typeString();
		final Location location = cast.location();
		if (Type.getIntType(s) == null) {
			throw new SyntaxException(Messages.expressionNotSupportedInConstant(), location);
		}

		final Expression subExpression = resolveConstExpression(cast.expression());
		return ExprCast.cast(s, subExpression, location);
	}

	private List<String> getAsmLines() {
		consume(TokenType.L_BRACE, true);
		final List<String> lines = new ArrayList<>();
		do {
			expectType(TokenType.STRING, null);
			final String s = consumeText();
			lines.add(s);
		}
		while (!isConsume(TokenType.R_BRACE));
		return lines;
	}

	@NotNull
	private List<Statement> getStatements() {
		expectType(TokenType.L_BRACE, Messages.expected("{"));
		consume();
		final List<Statement> statements = new ArrayList<>();
		while (true) {
			final Statement statement = getStatement();
			if (statement == null) {
				break;
			}

			statements.add(statement);
		}
		expectType(TokenType.R_BRACE, Messages.expectedStatementOrClosingBrace());
		consume();
		return statements;
	}

	@Nullable
	private Statement getStatement() {
		return switch (token.type()) {
			case IF -> handleIf();
			case FOR -> handleFor();
			case WHILE -> handleWhile();
			case RETURN -> handleReturn();
			case BREAK -> handleBreakOrContinue(TokenType.BREAK);
			case CONTINUE -> handleBreakOrContinue(TokenType.CONTINUE);
			case L_BRACE -> {
				final Location location = token.location();
				final List<Statement> statements = getStatements();
				yield new StmtCompound(statements, location);
			}
			default -> {
				final Location location = token.location();
				final Statement statement = getVarDeclarationOrExpressionStatement(location);
				//noinspection IfCanBeSwitch
				if (statement == null) {
					yield null;
				}

				if (statement instanceof StmtVarDeclaration
				    || statement instanceof StmtArrayDeclaration
				    || statement instanceof StmtAssign) {
					consumeSemiOrLineBreak();
					yield statement;
				}

				if (statement instanceof StmtExpr expr) {
					final Expression expression = expr.expression();
					if (expression instanceof ExprFuncCall) {
						consumeSemiOrLineBreak();
						yield statement;
					}
				}
				throw new SyntaxException(Messages.expectedStatement(), location);
			}
		};
	}

	@NotNull
	private List<Expression> getCallArgExpressions() {
		final List<Expression> argExpressions = new ArrayList<>();
		while (true) {
			if (token.type() == TokenType.R_PAREN) {
				consume(false);
				return argExpressions;
			}

			final Expression expression = getExpression();
			argExpressions.add(expression);
			if (token.type() != TokenType.R_PAREN) {
				expectType(TokenType.COMMA, Messages.expected(", or )"));
				consume();
			}
		}
	}

	@Nullable
	private Statement getSimpleStatement() {
		final Location location = token.location();
		final Statement statement = getVarDeclarationOrExpressionStatement(location);
		if (statement == null || statement instanceof StmtVarDeclaration) {
			return statement;
		}

		if (statement instanceof StmtAssign) {
			return statement;
		}

		throw new SyntaxException(Messages.expectVarDeclarationOrAssignment(), location);
	}

	@Nullable
	private Statement getVarDeclarationOrExpressionStatement(Location location) {
		final Expression left;
		if (token.type() == TokenType.IDENTIFIER) {
			final String identifier1 = token.text();
			consume(false);
			final String typeString = getTypeString(identifier1);
			if (token.type() == TokenType.IDENTIFIER) {
				final String identifier2 = token.text();
				consume(false);
				if (isConsume(TokenType.L_BRACKET)) {
					return getArrayDeclaration(typeString, identifier2, location);
				}

				Expression expression = null;
				if (isConsume(TokenType.EQUAL)) {
					expression = getExpression();
				}
				return new StmtVarDeclaration(typeString, identifier2, expression, location);
			}

			left = getExpressionPrimaryDot(identifier1, location);
		}
		else {
			left = getExpressionPrimary(location);
			if (left == null) {
				return null;
			}
		}

		switch (left) {
		case ExprArrayAccess ignored -> {
		}
		case ExprFuncCall ignored -> {
			return new StmtExpr(left);
		}
		case ExprMemberAccess ignored -> {
		}
		case ExprVarAccess ignored -> {
		}
		case ExprUnary unary -> {
			if (unary.op() != ExprUnary.Op.Deref) {
				throw new SyntaxException(Messages.expectedLValue(), location);
			}
		}
		default -> throw new SyntaxException(Messages.expectedLValue(), location);
		}

		final Location equalLocation = token.location();
		switch (token.type()) {
		case EQUAL -> {
			consume();
			final Expression right = getExpression();
			return new StmtAssign(left, right, equalLocation);
		}
		case PLUS_EQ -> {
			return handleBinaryAssignment(ExprBinary.Op.Add, left, equalLocation);
		}
		case MINUS_EQ -> {
			return handleBinaryAssignment(ExprBinary.Op.Sub, left, equalLocation);
		}
		case STAR_EQ -> {
			return handleBinaryAssignment(ExprBinary.Op.Multiply, left, equalLocation);
		}
		case SLASH_EQ -> {
			return handleBinaryAssignment(ExprBinary.Op.Divide, left, equalLocation);
		}
		case PERCENT_EQ -> {
			return handleBinaryAssignment(ExprBinary.Op.Mod, left, equalLocation);
		}
		case AMP_EQ -> {
			return handleBinaryAssignment(ExprBinary.Op.And, left, equalLocation);
		}
		case PIPE_EQ -> {
			return handleBinaryAssignment(ExprBinary.Op.Or, left, equalLocation);
		}
		case CARET_EQ -> {
			return handleBinaryAssignment(ExprBinary.Op.Xor, left, equalLocation);
		}
		case LT_LT_EQ -> {
			return handleBinaryAssignment(ExprBinary.Op.ShiftLeft, left, equalLocation);
		}
		case GT_GT_EQ -> {
			return handleBinaryAssignment(ExprBinary.Op.ShiftRight, left, equalLocation);
		}
		case null, default -> throw new SyntaxException(Messages.expected("=, +=, -=, ..."), token.location());
		}
	}

	private Statement handleBinaryAssignment(ExprBinary.Op op, Expression left, Location location) {
		consume();
		final Expression right = getExpression();
		return new StmtAssign(left,
		                      new ExprBinary(op, left, right, location),
		                      location);
	}

	@NotNull
	private StmtArrayDeclaration getArrayDeclaration(String typeString, String name, Location location) {
		final Expression expression = getExpression();
		final Expression resolvedExpression = resolveConstExpression(expression);
		if (resolvedExpression instanceof ExprIntLiteral literal) {
			final int size = literal.value();
			if (size > 0) {
				consume(TokenType.R_BRACKET, false);
				return new StmtArrayDeclaration(typeString, name, size, location);
			}
		}

		throw new SyntaxException(Messages.expectedIntegerConstant(), expression.location());
	}

	@NotNull
	private String getTypeString(String identifier) {
		final StringBuilder typeBuilder = new StringBuilder(identifier);
		while (isConsume(TokenType.STAR, false)) {
			typeBuilder.append("*");
		}
		return typeBuilder.toString();
	}

	@NotNull
	private StmtIf handleIf() {
		final Location location = token.location();
		consume(TokenType.IF, true);

		final Expression condition = getExpression();

		final List<Statement> thenStatements = getStatements();
		List<Statement> elseStatements = List.of();
		if (isConsume(TokenType.ELSE)) {
			if (token.type() == TokenType.IF) {
				elseStatements = List.of(handleIf());
			}
			else {
				elseStatements = getStatements();
			}
		}
		return new StmtIf(condition, thenStatements, elseStatements, location);
	}

	@NotNull
	private Statement handleFor() {
		final Location location = token.location();
		consume(TokenType.FOR, true);

		final boolean isParen = isConsume(TokenType.L_PAREN);
		final List<Statement> initialization = getCommaSeparatedSimpleStatements();
		consume(TokenType.SEMI, true);
		final Expression condition;
		if (isConsume(TokenType.SEMI)) {
			condition = new ExprBoolLiteral(true, location);
		}
		else {
			condition = getExpression();
			consume(TokenType.SEMI, true);
		}
		final List<Statement> iterate = getCommaSeparatedSimpleStatements();
		if (isParen) {
			consume(TokenType.R_PAREN, true);
		}

		final List<Statement> bodyStatements = getStatements();
		if (initialization.isEmpty()) {
			return new StmtLoop(condition, bodyStatements, iterate, location);
		}

		initialization.add(new StmtLoop(condition, bodyStatements, iterate, location));
		return new StmtCompound(initialization, location);
	}

	@NotNull
	private List<Statement> getCommaSeparatedSimpleStatements() {
		final List<Statement> statements = new ArrayList<>();
		while (true) {
			final Statement statement = getSimpleStatement();
			if (statement != null) {
				statements.add(statement);
				if (token.type() == TokenType.COMMA) {
					consume();
					continue;
				}
			}
			break;
		}
		return statements;
	}

	@NotNull
	private Statement handleWhile() {
		final Location location = token.location();
		consume(TokenType.WHILE, true);

		final Expression condition = getExpression();

		final List<Statement> bodyStatements = getStatements();
		return new StmtLoop(condition, bodyStatements, List.of(), location);
	}

	@NotNull
	private StmtBreakContinue handleBreakOrContinue(TokenType expectedType) {
		final Location location = token.location();
		consume(expectedType, false);
		consumeSemiOrLineBreak();
		return new StmtBreakContinue(expectedType == TokenType.BREAK, location);
	}

	@NotNull
	private StmtReturn handleReturn() {
		final Location location = token.location();
		consume(TokenType.RETURN, false);

		Expression expression = null;
		if (token.type() == TokenType.SEMI || token.type() == TokenType.LINEBREAK) {
			consume();
		}
		else {
			expression = getExpression();
			consumeSemiOrLineBreak();
		}
		return new StmtReturn(expression, location);
	}

	@NotNull
	private Expression getExpression() {
		return getExpression(0);
	}

	@NotNull
	private Expression getExpression(int minPrecedence) {
		final Location location = token.location();
		final Expression primary = getExpressionPrimaryNotNull(location);
		return getExpression(primary, minPrecedence);
	}

	@NotNull
	private Expression getExpression(@NotNull Expression left, int minPrecedence) {
		while (true) {
			final int precedence = getPrecedence(token.type());
			if (precedence <= minPrecedence) {
				return left;
			}

			final Location location = token.location();
			final TokenType type = token.type();
			consume();
			if (type == TokenType.AS) {
				left = getCast(left);
				continue;
			}

			final Expression right = getExpression(precedence);
			left = switch (type) {
				case PLUS -> new ExprBinary(ExprBinary.Op.Add, left, right, location);
				case MINUS -> new ExprBinary(ExprBinary.Op.Sub, left, right, location);
				case STAR -> new ExprBinary(ExprBinary.Op.Multiply, left, right, location);
				case SLASH -> new ExprBinary(ExprBinary.Op.Divide, left, right, location);
				case PERCENT -> new ExprBinary(ExprBinary.Op.Mod, left, right, location);
				case LT_LT -> new ExprBinary(ExprBinary.Op.ShiftLeft, left, right, location);
				case GT_GT -> new ExprBinary(ExprBinary.Op.ShiftRight, left, right, location);

				case EXCL_EQ -> new ExprBinary(ExprBinary.Op.NotEquals, left, right, location);

				case LT -> new ExprBinary(ExprBinary.Op.Lt, left, right, location);
				case LT_EQ -> new ExprBinary(ExprBinary.Op.LtEq, left, right, location);
				case EQ_EQ -> new ExprBinary(ExprBinary.Op.Equals, left, right, location);
				case GT_EQ -> new ExprBinary(ExprBinary.Op.GtEq, left, right, location);
				case GT -> new ExprBinary(ExprBinary.Op.Gt, left, right, location);

				case AMP -> new ExprBinary(ExprBinary.Op.And, left, right, location);
				case AMP_AMP -> new ExprBinary(ExprBinary.Op.AndLog, left, right, location);
				case PIPE -> new ExprBinary(ExprBinary.Op.Or, left, right, location);
				case PIPE_PIPE -> new ExprBinary(ExprBinary.Op.OrLog, left, right, location);
				case CARET -> new ExprBinary(ExprBinary.Op.Xor, left, right, location);
				default -> throw new IllegalStateException("Unsupported operation " + type);
			};
		}
	}

	@NotNull
	private Expression getCast(@NotNull Expression left) {
		final boolean expectClosingParen = token.type() == TokenType.L_PAREN;
		if (expectClosingParen) {
			consume(false);
		}
		final Location location = token.location();
		expectType(TokenType.IDENTIFIER, Messages.expected("( or type"));
		String typeString = token.text();
		consume(false);
		if (expectClosingParen) {
			typeString = getTypeString(typeString);
			expectType(TokenType.R_PAREN, Messages.expected(")"));
			consume(false);
		}
		left = ExprCast.cast(typeString, left, location);
		return left;
	}

	@NotNull
	private Expression getExpressionPrimaryNotNull(Location location) {
		final Expression primary = getExpressionPrimary(location);
		if (primary == null) {
			throw new SyntaxException(Messages.expectedExpression(), location);
		}
		return primary;
	}

	@Nullable
	private Expression getExpressionPrimary(Location location) {
		return switch (token.type()) {
			case INT_LITERAL -> {
				final int value = token.intValue();
				final String text = token.text();
				consume(false);
				if (text.isEmpty()) {
					yield new ExprIntLiteral(value, location);
				}

				final Type type = Type.getIntType(text);
				if (type == null) {
					throw new SyntaxException(Messages.noValidTypeSuffix(text), location);
				}
				yield ExprIntLiteral.of(value, type, location);
			}
			case TRUE, FALSE -> {
				final boolean value = token.type() == TokenType.TRUE;
				consume(false);
				yield new ExprBoolLiteral(value, location);
			}
			case STRING -> {
				final String text = token.text();
				consume(false);
				yield new ExprStringLiteral(text, -1, location);
			}
			case L_PAREN -> {
				consume(false);
				final Expression expression = getExpression();
				expectType(TokenType.R_PAREN, Messages.expected(")"));
				consume(false);
				yield expression;
			}
			case IDENTIFIER -> {
				final String identifier = token.text();
				consume(false);
				yield getExpressionPrimaryDot(identifier, location);
			}
			case AMP -> getUnary(ExprUnary.Op.AddrOf, location);
			case STAR -> getUnary(ExprUnary.Op.Deref, location);
			case MINUS -> getUnary(ExprUnary.Op.Neg, location);
			case TILDE -> getUnary(ExprUnary.Op.Com, location);
			case EXCL -> getUnary(ExprUnary.Op.NotLog, location);
			default -> null;
		};
	}

	@NotNull
	private Expression getUnary(ExprUnary.Op op, Location location) {
		consume();
		if (op == ExprUnary.Op.Neg && token.type() == TokenType.INT_LITERAL) {
			return getNegativeIntLiteral(location);
		}
		final Location exprLocation = token.location();
		final Expression expression = getExpressionPrimaryNotNull(exprLocation);
		return new ExprUnary(op, expression, location);
	}

	@NotNull
	private Expression getNegativeIntLiteral(Location location) {
		final int value = token.intValue();
		final String text = token.text();
		final Location literalLocation = token.location();
		consume(false);
		if (text.isEmpty()) {
			return new ExprIntLiteral(-value, location);
		}
		final Type type = Type.getIntType(text);
		if (type == null) {
			throw new SyntaxException(Messages.noValidTypeSuffix(text), literalLocation);
		}
		return ExprIntLiteral.of(-value, type, location);
	}

	@NotNull
	private Expression getExpressionPrimaryDot(String identifier, Location location) {
		Expression expression = getExpressionPrimary(identifier, location);
		if (isConsume(TokenType.DOT)) {
			final Location memberLocation = token.location();
			expectType(TokenType.IDENTIFIER, null);
			final String member = token.text();
			consume(false);
			expression = new ExprMemberAccess(expression, member, null, memberLocation);
		}
		return expression;
	}

	@NotNull
	private Expression getExpressionPrimary(String identifier, Location location) {
		if (isConsume(TokenType.L_PAREN)) {
			final List<Expression> args = getCallArgExpressions();
			return new ExprFuncCall(identifier, args, location);
		}

		final Expression expression = getExpressionIdentifier(identifier, location);
		if (expression instanceof ExprVarAccess varAccess
		    && isConsume(TokenType.L_BRACKET)) {
			final Expression bracketExpression = getExpression();
			consume(TokenType.R_BRACKET, false);
			return new ExprArrayAccess(varAccess, null, bracketExpression);
		}
		return expression;
	}

	@NotNull
	private Expression getExpressionIdentifier(String identifier, Location location) {
		final Expression constantExpression = project.getConstant(identifier);
		if (constantExpression != null) {
			return switch (constantExpression) {
				case ExprBoolLiteral literal -> new ExprBoolLiteral(literal.value(), location);
				case ExprIntLiteral literal -> new ExprIntLiteral(literal.value(), location);
				case ExprCast cast -> ExprCast.cast(cast.typeString(), cast.expression(), location);
				default -> throw new IllegalStateException(String.valueOf(constantExpression));
			};
		}

		return new ExprVarAccess(identifier, location);
	}

	@NotNull
	private String consumeIdentifier() {
		expectType(TokenType.IDENTIFIER, null);
		return consumeText();
	}

	@NotNull
	private String consumeText() {
		final String text = token.text();
		consume();
		return text;
	}

	private void expectType(@NotNull TokenType type, @Nullable String message) {
		if (token.type() != type) {
			if (message == null) {
				message = "Expected " + type + " but got " + token.type();
			}
			throw new SyntaxException(message, token.location());
		}
	}

	private boolean isConsume(@NotNull TokenType type) {
		return isConsume(type, true);
	}

	private boolean isConsume(@NotNull TokenType type, boolean skipLineBreaks) {
		if (token.type() != type) {
			return false;
		}

		consume(skipLineBreaks);
		return true;
	}

	private void consumeSemiOrLineBreak() {
		if (token.type() != TokenType.SEMI
		    && token.type() != TokenType.LINEBREAK
		    && token.type() != TokenType.EOF) {
			throw new SyntaxException("Expected line-break or semicolon but got " + token, token.location());
		}
		consume();
	}

	private void consume(@NotNull TokenType type, boolean skipLineBreaks) {
		expectType(type, null);
		consume(skipLineBreaks);
	}

	private void consume() {
		consume(true);
	}

	private void consume(boolean skipLineBreaks) {
		while (true) {
			this.token = lexer.next();
			final TokenType type = token.type();
			if (type == TokenType.WHITESPACE
			    || type == TokenType.COMMENT) {
				continue;
			}
			if (type == TokenType.LINEBREAK && skipLineBreaks) {
				continue;
			}
			return;
		}
	}

	// see https://en.cppreference.com/w/c/language/operator_precedence
	private static int getPrecedence(TokenType type) {
		return switch (type) {
			case PIPE_PIPE -> 1;
			case AMP_AMP -> 2;
			case PIPE -> 3;
			case CARET -> 4;
			case AMP -> 5;
			case EQ_EQ, EXCL_EQ -> 6;
			case LT, LT_EQ, GT_EQ, GT -> 7;
			case LT_LT, GT_GT -> 8;
			case PLUS, MINUS -> 9;
			case STAR, SLASH, PERCENT -> 10;
			case AS -> 11;
			default -> 0;
		};
	}

	private interface IncludeHandler {
		void parse(@NotNull String fileName, @NotNull Location location);

		void parse();
	}

	private static final class FileIncludeHandler implements IncludeHandler {
		private final Path file;
		private final FileIncludeHandler parent;
		private final Project args;

		public FileIncludeHandler(@NotNull Path file, @Nullable FileIncludeHandler parent, @NotNull Project args) {
			this.file = file;
			this.parent = parent;
			this.args = args;
		}

		@Override
		public void parse(@NotNull String fileName, @NotNull Location location) {
			final Path includeFile = file.resolveSibling(fileName);
			if (alreadyIncluded(includeFile)) {
				throw new SyntaxException("File '" + fileName + "' is included recursively", location);
			}

			final FileIncludeHandler handler = new FileIncludeHandler(includeFile, this, args);
			handler.parse();
		}

		public void parse() {
			try (final BufferedReader reader = Files.newBufferedReader(file)) {
				final Parser parser = new Parser(new LexerImpl(() -> {
					try {
						return reader.read();
					}
					catch (IOException ex) {
						throw new UncheckedIOException(ex);
					}
				}), this, args);
				parser.parse();
			}
			catch (IOException e) {
				throw new UncheckedIOException(e);
			}
		}

		private boolean alreadyIncluded(Path file) {
			for (FileIncludeHandler handler = this; handler != null; handler = handler.parent) {
				if (handler.file.equals(file)) {
					return true;
				}
			}
			return false;
		}
	}

	private static final class Project {
		private final Map<String, Expression> constants = new HashMap<>();
		private final List<TypeDef> typeDefs = new ArrayList<>();
		private final List<Statement> globalVars = new ArrayList<>();
		private final List<Function> functions = new ArrayList<>();
		private final Set<String> defines;

		public Project(@NotNull Set<String> defines) {
			this.defines = defines;
		}

		@Nullable
		public Expression getConstant(@NotNull String name) {
			return constants.get(name);
		}

		public void setConst(@NotNull String name, @NotNull Expression expression) {
			final Expression prev = constants.put(name, expression);
			Utils.assertTrue(prev == null);
		}

		public void addFunction(@NotNull Function function) {
			functions.add(function);
		}

		public void addGlobalVar(@NotNull Statement declaration) {
			globalVars.add(declaration);
		}

		public void addTypeDef(@NotNull TypeDef typeDef) {
			typeDefs.add(typeDef);
		}

		public Program createProgram() {
			return new Program(typeDefs, globalVars, functions, List.of(), List.of());
		}
	}
}
