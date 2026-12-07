use MONKEY-TYPING;
augment class Str   { method kb2-shout() { self.uc ~ '!' } }
augment class Array { method kb2-second() { self[1] } }
augment class Cool  { method kb2-cool() { 'cool' } }
augment class Num   { method kb2-half() { self / 2 } }
augment class IO::Path { method kb2-name() { self.basename } }
