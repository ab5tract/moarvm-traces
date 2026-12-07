use KB2Role;
role KB2Role[::T, ::U] is export { has T $.x is rw; has U $.y is rw; method kind() { 'two parameters' } }
class KB2RoleUser does KB2Role[Int] is export { }
class KB2RoleUserTwo does KB2Role[Int, Str] is export { }
