role KB2Tagged is export { has $.tag is rw }
our constant KB2-TAGGED-INT is export = 42 but KB2Tagged;
our constant KB2-TAGGED-STR is export = 'text' but KB2Tagged;
BEGIN { KB2-TAGGED-INT.tag = 'int tag'; KB2-TAGGED-STR.tag = 'str tag' }
