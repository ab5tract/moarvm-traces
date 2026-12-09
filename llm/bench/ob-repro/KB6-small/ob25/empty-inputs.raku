# OB25, widened, from Raku without nqp:: ops: methods on empty strings,
# buffers and lists, for zero-size-census.py. Each step prints one line.
sub step($name, &code) {
    my $result = 'returned';
    { code(); CATCH { default { $result = 'DIED ' ~ .message } } }
    say "STEP $name: $result";
}
step('.NFC .NFD .NFKC .NFKD', { "".NFC; "".NFD; "".NFKC; "".NFKD });
step('.ords', { "".ords.List });
step('Uni.new', { Uni.new.Str });
for <utf8 utf8-c8 utf16 utf16le utf16be ascii iso-8859-1 windows-1252 windows-1251 windows-932 gb2312 gb18030> -> $encoding {
    step(".encode $encoding", { "".encode($encoding) });
    step("Buf.decode $encoding", { Buf.new.decode($encoding) });
}
step('.flip', { "".flip });
step('x 0', { "abc" x 0 });
step('.join of none', { ().join(",") });
step('.comb .split', { "".comb.List; "".split(",").List });
step('.lc .uc .fc .tc', { "".lc; "".uc; "".fc; "".tc });
step('.trans', { "".trans("a" => "b") });
step('.samemark', { "".samemark("a") });
step('sprintf', { sprintf("") });
step('.Numeric', { try "".Numeric });
step('blob8.new', { blob8.new.list });
step('array[int].new', { my int @a; @a.elems });
