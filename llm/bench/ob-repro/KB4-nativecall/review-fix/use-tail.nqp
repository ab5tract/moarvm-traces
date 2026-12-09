# Loads KBRTail and asks the view of @!a for its length.
use KBRTail;
my $type := nqp::atkey(KBRHolder.WHO, 'KBRTailLast');
say('loaded: size ' ~ nqp::nativecallsizeof($type));
my $object := nqp::create($type);
my $view := nqp::getattr($object, $type, '@!a');
try { say('elems ' ~ nqp::elems($view)); CATCH { say('elems refused: ' ~ ~$!) } }
