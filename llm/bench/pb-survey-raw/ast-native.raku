use experimental :rakuast;
my $ast = RakuAST::StatementList.new(
  RakuAST::Statement::Expression.new(
    expression => RakuAST::Native.new(
      scope  => 'my',
      name   => RakuAST::Name.from-identifier('myint8'),
      repr   => 'P6int',
      traits => (
        RakuAST::Trait::Is.new-from-type(type => RakuAST::Type::Simple.from-identifier('Int')),
        RakuAST::Trait::Is.new(
          name     => RakuAST::Name.from-identifier('nativesize'),
          argument => RakuAST::Circumfix::Parentheses.new(
            RakuAST::SemiList.new(RakuAST::Statement::Expression.new(expression => RakuAST::IntLiteral.new(8))))),
      ),
      body   => RakuAST::Block.new(body => RakuAST::Blockoid.new(RakuAST::StatementList.new))
    )
  ),
  RakuAST::Statement::Expression.new(
    expression => RakuAST::VarDeclaration::Simple.new(
      type        => RakuAST::Type::Simple.from-identifier('myint8'),
      sigil       => '$',
      desigilname => RakuAST::Name.from-identifier('x'),
      initializer => RakuAST::Initializer::Assign.new(RakuAST::IntLiteral.new(300))
    )
  ),
  RakuAST::Statement::Expression.new(expression => RakuAST::Var::Lexical.new('$x'))
);
say "AST: ", EVAL($ast);
say "Str: ", EVAL($ast.DEPARSE);
