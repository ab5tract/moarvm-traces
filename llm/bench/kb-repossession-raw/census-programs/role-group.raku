use KB2Role;
use KB2RoleMore;
say KB2RoleUser.new(x => 1).kind, '; ', KB2RoleUserTwo.new(x => 1, y => 'y').kind;
my class Local does KB2Role[Str] { }
say Local.new(x => 'x').x;
