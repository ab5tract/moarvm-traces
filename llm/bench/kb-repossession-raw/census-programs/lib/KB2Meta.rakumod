my method kb2-meta(Int:D:) { 'meta ' ~ self }
BEGIN {
    Int.^add_method('kb2-meta', &kb2-meta);
    Int.^compose;
}
