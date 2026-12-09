unit module KB4Native;
use NativeCall;
sub kb4-abs(int32 --> int32) is native is symbol('abs') is export { * }
sub kb4-labs(long --> long) is native is symbol('labs') is export { * }
# kb4-abs is called while this module is compiled: its body is built then.
BEGIN kb4-abs(-3);
