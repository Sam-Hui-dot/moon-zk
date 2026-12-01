var $reinterpret_view = new DataView(new ArrayBuffer(8));
function $i64_reinterpret_f64(a) {
  $reinterpret_view.setBigUint64(0, BigInt.asUintN(64, a), false);
  return $reinterpret_view.getFloat64(0, false);
}
function _M0TPC28internal7strconv9FloatInfo(param0, param1, param2) {
  this.mantissa_bits = param0;
  this.exponent_bits = param1;
  this.bias = param2;
}
function _M0DTPC14json4Json4Null() {}
_M0DTPC14json4Json4Null.prototype.$tag = 0;
var _M0DTPC14json4Json4Null__ = new _M0DTPC14json4Json4Null();
function _M0DTPC14json4Json4True() {}
_M0DTPC14json4Json4True.prototype.$tag = 1;
var _M0DTPC14json4Json4True__ = new _M0DTPC14json4Json4True();
function _M0DTPC14json4Json5False() {}
_M0DTPC14json4Json5False.prototype.$tag = 2;
var _M0DTPC14json4Json5False__ = new _M0DTPC14json4Json5False();
function _M0DTPC14json4Json6Number(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json4Json6Number.prototype.$tag = 3;
function _M0DTPC14json4Json6String(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json6String.prototype.$tag = 4;
function _M0DTPC14json4Json5Array(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json5Array.prototype.$tag = 5;
function _M0DTPC14json4Json6Object(param0) {
  this._0 = param0;
}
_M0DTPC14json4Json6Object.prototype.$tag = 6;
function _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(param0, param1, param2, param3) {
  this.l0 = param0;
  this.l1 = param1;
  this.l2 = param2;
  this.l3 = param3;
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(param0) {
  this.v = param0;
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(param0, param1) {
  this.c0 = param0;
  this.c1 = param1;
}
class $PanicError extends Error {}
function $panic(message) {
  throw new $PanicError(message);
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(param0) {
  this.v = param0;
}
function _M0TPC16string10StringView(param0, param1, param2) {
  this.str = param0;
  this.start = param1;
  this.end = param2;
}
function $oob() {
  throw new Error("Index out of bounds");
}
function _M0TPB13StringBuilder(param0) {
  this.val = param0;
}
var _M0FPB12random__seed = () => {
  const cryptoObj = globalThis.crypto;
  if (cryptoObj != null && typeof cryptoObj.getRandomValues === "function") {
    try {
      const array = new Uint32Array(1);
      cryptoObj.getRandomValues(array);
      return array[0] | 0; // Convert to signed 32
    } catch (_) {
      // The host refuses Web Crypto here, e.g. Workers at module load
    }
  }
  return Math.floor(Math.random() * 0x100000000) | 0; // Fallback to Math.random
};
var _M0FPB19int__to__string__js = (x, radix) => {
  return x.toString(radix);
};
var _M0FPB21int64__to__string__js = (num, radix) => BigInt.asIntN(64, num).toString(radix);
function _M0TPB4IterGUsRPC14json4JsonEE(param0, param1) {
  this.f = param0;
  this.size_hint = param1;
}
function $make_array_len_and_init(a, b) {
  const arr = new Array(a);
  arr.fill(b);
  return arr;
}
function _M0TPB9ArrayViewGkE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function $makebytes(a, b) {
  const arr = new Uint8Array(a);
  if (b !== 0) {
    arr.fill(b);
  }
  return arr;
}
function _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB3MapGssE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB3MapGibE(param0, param1, param2, param3, param4, param5, param6) {
  this.entries = param0;
  this.size = param1;
  this.capacity = param2;
  this.capacity_mask = param3;
  this.grow_at = param4;
  this.head = param5;
  this.tail = param6;
}
function _M0TPB5EntryGsRPC14json4JsonE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGssE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB5EntryGibE(param0, param1, param2, param3, param4, param5) {
  this.prev = param0;
  this.next = param1;
  this.psl = param2;
  this.hash = param3;
  this.key = param4;
  this.value = param5;
}
function _M0TPB8MutLocalGORPB5EntryGsRPC14json4JsonEE(param0) {
  this.val = param0;
}
function _M0TPB8MutLocalGiE(param0) {
  this.val = param0;
}
function _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGsE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPC16result6ResultGUiRPC16string10StringViewbERPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGUiRPC16string10StringViewbERPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGUiRPC16string10StringViewbERPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGUiRPC16string10StringViewbERPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC15error5Error59Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidFieldElement(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error59Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidFieldElement.prototype.$tag = 14;
function _M0DTPC15error5Error57Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidCurvePoint(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error57Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidCurvePoint.prototype.$tag = 13;
function _M0DTPC15error5Error55Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidSubgroup(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error55Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidSubgroup.prototype.$tag = 12;
function _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidR1cs(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidR1cs.prototype.$tag = 11;
function _M0DTPC15error5Error61Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eUnsatisfiedConstraint(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error61Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eUnsatisfiedConstraint.prototype.$tag = 10;
function _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidProof(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidProof.prototype.$tag = 9;
function _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson.prototype.$tag = 8;
function _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput.prototype.$tag = 7;
function _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure.prototype.$tag = 6;
function _M0DTPC15error5Error52moonbitlang_2fcore_2fjson_2eParseError_2eInvalidChar(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC15error5Error52moonbitlang_2fcore_2fjson_2eParseError_2eInvalidChar.prototype.$tag = 5;
function _M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof() {}
_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof.prototype.$tag = 4;
var _M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__ = new _M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof();
function _M0DTPC15error5Error54moonbitlang_2fcore_2fjson_2eParseError_2eInvalidNumber(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC15error5Error54moonbitlang_2fcore_2fjson_2eParseError_2eInvalidNumber.prototype.$tag = 3;
function _M0DTPC15error5Error59moonbitlang_2fcore_2fjson_2eParseError_2eInvalidIdentEscape(param0) {
  this._0 = param0;
}
_M0DTPC15error5Error59moonbitlang_2fcore_2fjson_2eParseError_2eInvalidIdentEscape.prototype.$tag = 2;
function _M0DTPC15error5Error53moonbitlang_2fcore_2fjson_2eParseError_2eDuplicateKey(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC15error5Error53moonbitlang_2fcore_2fjson_2eParseError_2eDuplicateKey.prototype.$tag = 1;
function _M0DTPC15error5Error59moonbitlang_2fcore_2fjson_2eParseError_2eDepthLimitExceeded() {}
_M0DTPC15error5Error59moonbitlang_2fcore_2fjson_2eParseError_2eDepthLimitExceeded.prototype.$tag = 0;
function _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGuRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGuRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGuRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGuRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGlRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGlRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGlRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGlRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGiRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGiRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGORPC28internal7strconv6NumberRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGORPC28internal7strconv6NumberRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGdRPB7FailureE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGdRPB7FailureE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGdRPB7FailureE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGdRPB7FailureE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0TPC28internal7strconv6Number(param0, param1, param2, param3) {
  this.exponent = param0;
  this.mantissa = param1;
  this.negative = param2;
  this.many_digits = param3;
}
function _M0DTPC16result6ResultGdRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGdRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGdRPC15error5ErrorE2Ok.prototype.$tag = 1;
function $i64_clz(a) {
  a = BigInt.asUintN(64, a);
  if (a === 0n) return 64;
  const hi = Number(a >> 32n);
  if (hi !== 0) {
    return Math.clz32(hi);
  }
  return 32 + Math.clz32(Number(a & 0xffffffffn));
}
function _M0DTPC16result6ResultGlRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGlRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGlRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGlRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGiRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGiRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRPC15error5ErrorE2Ok.prototype.$tag = 1;
function _M0TPC28internal7strconv12EiselProduct(param0, param1) {
  this.lo = param0;
  this.hi = param1;
}
function _M0TPC28internal7strconv7Decimal(param0, param1, param2, param3, param4, param5) {
  this.digits = param0;
  this.digits_num = param1;
  this.decimal_point = param2;
  this.negative = param3;
  this.truncated = param4;
  this.overflowed = param5;
}
function _M0DTPC16result6ResultGRPC28internal7strconv7DecimalRPC15error5ErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPC28internal7strconv7DecimalRPC15error5ErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRPC28internal7strconv7DecimalRPC15error5ErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPC28internal7strconv7DecimalRPC15error5ErrorE2Ok.prototype.$tag = 1;
function $f64_convert_i64_u(a) {
  return Number(a);
}
function _M0DTPC16option6OptionGdE4None() {}
_M0DTPC16option6OptionGdE4None.prototype.$tag = 0;
var _M0DTPC16option6OptionGdE4None__ = new _M0DTPC16option6OptionGdE4None();
function _M0DTPC16option6OptionGdE4Some(param0) {
  this._0 = param0;
}
_M0DTPC16option6OptionGdE4Some.prototype.$tag = 1;
function _M0TPC14json8Position(param0, param1) {
  this.line = param0;
  this.column = param1;
}
function _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGcRPC14json10ParseErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGcRPC14json10ParseErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGcRPC14json10ParseErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGcRPC14json10ParseErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGiRPC14json10ParseErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRPC14json10ParseErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGiRPC14json10ParseErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRPC14json10ParseErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGsRPC14json10ParseErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGsRPC14json10ParseErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGsRPC14json10ParseErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGsRPC14json10ParseErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGuRPC14json10ParseErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGuRPC14json10ParseErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGuRPC14json10ParseErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGuRPC14json10ParseErrorE2Ok.prototype.$tag = 1;
function $f64_convert_i64(a) {
  return Number(BigInt.asIntN(64, a));
}
function _M0TPC14json11LexedNumber(param0, param1) {
  this.repr = param0;
  this.value = param1;
}
function _M0TPC14json14JsonNumberScan(param0, param1, param2, param3, param4) {
  this.negative = param0;
  this.is_integer = param1;
  this.mantissa = param2;
  this.exponent = param3;
  this.many_digits = param4;
}
function _M0TPC14json12ParseContext(param0, param1, param2, param3, param4) {
  this.offset = param0;
  this.input = param1;
  this.end_offset = param2;
  this.reject_duplicate_keys = param3;
  this.preserve_number_repr = param4;
}
function _M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE2Ok.prototype.$tag = 1;
function _M0TPB9ArrayViewGUsRPC14json4JsonEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0TPB5ArrayGRPC14json4JsonE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPC14json11ParserStack9Outermost() {}
_M0DTPC14json11ParserStack9Outermost.prototype.$tag = 0;
var _M0DTPC14json11ParserStack9Outermost__ = new _M0DTPC14json11ParserStack9Outermost();
function _M0DTPC14json11ParserStack11InsideArray(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json11ParserStack11InsideArray.prototype.$tag = 1;
function _M0DTPC14json11ParserStack12InsideObject(param0, param1, param2) {
  this._0 = param0;
  this._1 = param1;
  this._2 = param2;
}
_M0DTPC14json11ParserStack12InsideObject.prototype.$tag = 2;
function _M0TPB5ArrayGsE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRPC14json10WriteFrameE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPC14json10WriteFrame5Array(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json10WriteFrame5Array.prototype.$tag = 0;
function _M0DTPC14json10WriteFrame6Object(param0, param1) {
  this._0 = param0;
  this._1 = param1;
}
_M0DTPC14json10WriteFrame6Object.prototype.$tag = 1;
function _M0TPB5ArrayGcE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB9ArrayViewGUibEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(param0, param1, param2) {
  this.c0 = param0;
  this.c1 = param1;
  this.c2 = param2;
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(param0, param1) {
  this.c0 = param0;
  this.c1 = param1;
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk9LineCoeff(param0, param1, param2) {
  this.c0 = param0;
  this.c3 = param1;
  this.c4 = param2;
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk8G2Affine(param0, param1, param2) {
  this.x = param0;
  this.y = param1;
  this.infinity = param2;
}
function _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk7G2HomogE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk7G2Homog(param0, param1, param2) {
  this.x = param0;
  this.y = param1;
  this.z = param2;
}
function _M0TPB5ArrayGURP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPC16result6ResultGsRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGsRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGsRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGsRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGRPB5ArrayGRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPB5ArrayGRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRPB5ArrayGRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPB5ArrayGRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGRPB3MapGsRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPB3MapGsRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRPB3MapGsRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPB3MapGsRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGRPC14json4JsonRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPC14json4JsonRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRPC14json4JsonRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPC14json4JsonRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FpRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FpRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FpRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FpRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk3Fq2RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk3Fq2RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk3Fq2RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk3Fq2RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0TP215Sam_2dHui_2ddot9moon_2dzk8G1Affine(param0, param1, param2) {
  this.x = param0;
  this.y = param1;
  this.infinity = param2;
}
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0TP215Sam_2dHui_2ddot9moon_2dzk12G2Projective(param0, param1, param2) {
  this.x = param0;
  this.y = param1;
  this.z = param2;
}
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0TP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKey(param0, param1, param2, param3, param4) {
  this.alpha_g1 = param0;
  this.beta_g2 = param1;
  this.gamma_g2 = param2;
  this.delta_g2 = param3;
  this.ic = param4;
}
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk5ProofRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk5ProofRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk5ProofRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk5ProofRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0TP215Sam_2dHui_2ddot9moon_2dzk5Proof(param0, param1, param2) {
  this.a = param0;
  this.b = param1;
  this.c = param2;
}
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FrRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FrRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FrRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FrRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0TP215Sam_2dHui_2ddot9moon_2dzk12G1Projective(param0, param1, param2) {
  this.x = param0;
  this.y = param1;
  this.z = param2;
}
function _M0DTPC16result6ResultGbRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGbRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGbRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGbRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0TP215Sam_2dHui_2ddot9moon_2dzk12ZkRunSummary(param0, param1, param2, param3, param4, param5, param6) {
  this.circuit = param0;
  this.num_wires = param1;
  this.num_public = param2;
  this.num_constraints = param3;
  this.witness_satisfied = param4;
  this.proof_verified = param5;
  this.public_inputs = param6;
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination(param0) {
  this.terms = param0;
}
function _M0TPB5ArrayGUiRP215Sam_2dHui_2ddot9moon_2dzk2FrEE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder(param0, param1, param2, param3, param4, param5) {
  this.name = param0;
  this.num_public = param1;
  this.has_private = param2;
  this.wire_names = param3;
  this.witness = param4;
  this.constraints = param5;
}
function _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk10ConstraintE(param0, param1) {
  this.buf = param0;
  this.len = param1;
}
function _M0DTPC16result6ResultGiRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGiRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGiRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0TP215Sam_2dHui_2ddot9moon_2dzk10Constraint(param0, param1, param2, param3) {
  this.a = param0;
  this.b = param1;
  this.c = param2;
  this.label = param3;
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk4R1cs(param0, param1, param2, param3, param4) {
  this.name = param0;
  this.num_public = param1;
  this.num_wires = param2;
  this.wire_names = param3;
  this.constraints = param4;
}
function _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0TP215Sam_2dHui_2ddot9moon_2dzk7SeedRng(param0) {
  this.state = param0;
}
function _M0TP215Sam_2dHui_2ddot9moon_2dzk10ProvingKey(param0, param1, param2, param3, param4, param5, param6, param7) {
  this.vk = param0;
  this.beta_g1 = param1;
  this.delta_g1 = param2;
  this.a_query = param3;
  this.b_g1_query = param4;
  this.b_g2_query = param5;
  this.l_query = param6;
  this.h_query = param7;
}
function _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk10ProvingKeyRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk10ProvingKeyRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk10ProvingKeyRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk10ProvingKeyRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G1ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G1ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G1ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G1ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G2ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G2ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G2ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G2ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function _M0TPB9ArrayViewGUssEE(param0, param1, param2) {
  this.buf = param0;
  this.start = param1;
  this.end = param2;
}
function _M0DTPC16result6ResultGRPB3MapGssERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPB3MapGssERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err.prototype.$tag = 0;
function _M0DTPC16result6ResultGRPB3MapGssERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(param0) {
  this._0 = param0;
}
_M0DTPC16result6ResultGRPB3MapGssERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok.prototype.$tag = 1;
function $i64_trunc_f64(a) {
  if (Number.isNaN(a)) return 0n;
  if (a >= 9223372036854775807) return 9223372036854775807n;
  if (a <= -9223372036854775808) return 9223372036854775808n;
  return BigInt.asUintN(64, BigInt(Math.trunc(a)));
}
function _M0DTPC16option6OptionGORP215Sam_2dHui_2ddot9moon_2dzk2FrE4None() {}
_M0DTPC16option6OptionGORP215Sam_2dHui_2ddot9moon_2dzk2FrE4None.prototype.$tag = 0;
var _M0DTPC16option6OptionGORP215Sam_2dHui_2ddot9moon_2dzk2FrE4None__ = new _M0DTPC16option6OptionGORP215Sam_2dHui_2ddot9moon_2dzk2FrE4None();
function _M0DTPC16option6OptionGORP215Sam_2dHui_2ddot9moon_2dzk2FrE4Some(param0) {
  this._0 = param0;
}
_M0DTPC16option6OptionGORP215Sam_2dHui_2ddot9moon_2dzk2FrE4Some.prototype.$tag = 1;
var _M0FP315Sam_2dHui_2ddot9moon_2dzk3web22register__browser__api = (proveFn, verifyFn) => {
  globalThis.MoonZk = {
    proveCircuit: (circuit, params = {}, opts = {}) =>
      JSON.parse(proveFn(circuit, JSON.stringify(params || {}), opts.tamper ? 1 : 0)),
    verifySnarkjs: (vkJson, publicJson, proofJson) => {
      const vkStr = typeof vkJson === "string" ? vkJson : JSON.stringify(vkJson);
      const pubStr = typeof publicJson === "string" ? publicJson : JSON.stringify(publicJson);
      const proofStr = typeof proofJson === "string" ? proofJson : JSON.stringify(proofJson);
      return JSON.parse(verifyFn(vkStr, pubStr, proofStr));
    },
  };
};
var _M0FP052String_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow = { method_0: _M0IP016_24default__implPB4Show6outputGsE, method_1: _M0IPC16string6StringPB4Show10to__string };
var _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger = { method_0: _M0IPB13StringBuilderPB6Logger13write__string, method_1: _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE, method_2: _M0IPB13StringBuilderPB6Logger11write__view, method_3: _M0IPB13StringBuilderPB6Logger11write__char, method_4: _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE, method_5: _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE };
var _M0FP049Int_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow = { method_0: _M0IP016_24default__implPB4Show6outputGiE, method_1: _M0IPC13int3IntPB4Show10to__string };
function _M0FP15Error22_2ato__string__default(_e) {
  return _M0FP15Error10_2amethods[_e.$tag]._0;
}
function _M0FP15Error10to__string(_e) {
  const _f = _M0FP15Error10_2amethods[_e.$tag]._1;
  return _f(_e);
}
var _M0FP15Error13_2amethods__0 = { _0: "", _1: _M0IP016_24default__implPB4Show10to__stringGRPC14json10ParseErrorE };
var _M0FP15Error13_2amethods__1 = { _0: "", _1: _M0IP016_24default__implPB4Show10to__stringGRPC14json10ParseErrorE };
var _M0FP15Error13_2amethods__2 = { _0: "", _1: _M0IP016_24default__implPB4Show10to__stringGRPC14json10ParseErrorE };
var _M0FP15Error13_2amethods__3 = { _0: "", _1: _M0IP016_24default__implPB4Show10to__stringGRPC14json10ParseErrorE };
var _M0FP15Error13_2amethods__4 = { _0: "", _1: _M0IP016_24default__implPB4Show10to__stringGRPC14json10ParseErrorE };
var _M0FP15Error13_2amethods__5 = { _0: "", _1: _M0IP016_24default__implPB4Show10to__stringGRPC14json10ParseErrorE };
var _M0FP15Error13_2amethods__6 = { _0: "", _1: _M0IP016_24default__implPB4Show10to__stringGRPB7FailureE };
var _M0FP15Error13_2amethods__7 = { _0: "Sam-Hui-dot/moon-zk.ZkError.InvalidInput", _1: _M0FP15Error22_2ato__string__default };
var _M0FP15Error13_2amethods__8 = { _0: "Sam-Hui-dot/moon-zk.ZkError.InvalidJson", _1: _M0FP15Error22_2ato__string__default };
var _M0FP15Error13_2amethods__9 = { _0: "Sam-Hui-dot/moon-zk.ZkError.InvalidProof", _1: _M0FP15Error22_2ato__string__default };
var _M0FP15Error14_2amethods__10 = { _0: "Sam-Hui-dot/moon-zk.ZkError.UnsatisfiedConstraint", _1: _M0FP15Error22_2ato__string__default };
var _M0FP15Error14_2amethods__11 = { _0: "Sam-Hui-dot/moon-zk.ZkError.InvalidR1cs", _1: _M0FP15Error22_2ato__string__default };
var _M0FP15Error14_2amethods__12 = { _0: "Sam-Hui-dot/moon-zk.ZkError.InvalidSubgroup", _1: _M0FP15Error22_2ato__string__default };
var _M0FP15Error14_2amethods__13 = { _0: "Sam-Hui-dot/moon-zk.ZkError.InvalidCurvePoint", _1: _M0FP15Error22_2ato__string__default };
var _M0FP15Error14_2amethods__14 = { _0: "Sam-Hui-dot/moon-zk.ZkError.InvalidFieldElement", _1: _M0FP15Error22_2ato__string__default };
var _M0FP15Error10_2amethods = [_M0FP15Error13_2amethods__0, _M0FP15Error13_2amethods__1, _M0FP15Error13_2amethods__2, _M0FP15Error13_2amethods__3, _M0FP15Error13_2amethods__4, _M0FP15Error13_2amethods__5, _M0FP15Error13_2amethods__6, _M0FP15Error13_2amethods__7, _M0FP15Error13_2amethods__8, _M0FP15Error13_2amethods__9, _M0FP15Error14_2amethods__10, _M0FP15Error14_2amethods__11, _M0FP15Error14_2amethods__12, _M0FP15Error14_2amethods__13, _M0FP15Error14_2amethods__14];
var _M0FPB18double__max__value = $i64_reinterpret_f64(9218868437227405311n);
var _M0FPB18double__min__value = $i64_reinterpret_f64(18442240474082181119n);
var _M0MPB4Iter4nextN6constrS417GUsRPC14json4JsonEE = 0;
var _M0MPB4Iter4nextN6constrS418GUsRPC14json4JsonEE = 0;
var _M0MPB4Iter4IterN6constrS429GUsRPC14json4JsonEE = 0;
var _M0FPC16double14not__a__number = $i64_reinterpret_f64(9221120237041090561n);
var _M0FPC16double8infinity = $i64_reinterpret_f64(9218868437227405312n);
var _M0FPC16double13neg__infinity = $i64_reinterpret_f64(18442240474082181120n);
var _M0FPC28internal7strconv14base__err__str = "invalid base";
var _M0FPC28internal7strconv15range__err__str = "value out of range";
var _M0FPC28internal7strconv16syntax__err__str = "invalid syntax";
var _M0FPC28internal7strconv17min__19digit__int = 1000000000000000000n;
var _M0FPC28internal7strconv27eisel__lemire__pow10__table = [18054884314459144840n, 1671618768450675795n, 11284302696536965525n, 1044761730281672372n, 14105378370671206906n, 5917638181279478369n, 17631722963339008632n, 16620419763454123769n, 11019826852086880395n, 10387762352158827356n, 13774783565108600494n, 8373016921771146291n, 17218479456385750618n, 1242899115359157055n, 10761549660241094136n, 5388497965526861063n, 13451937075301367670n, 6735622456908576329n, 16814921344126709587n, 17642900107990496220n, 10509325840079193492n, 8720969558280366185n, 13136657300098991865n, 10901211947850457732n, 16420821625123739831n, 18238200953240460069n, 10263013515702337394n, 18316404623416369399n, 12828766894627921743n, 13672133742415685941n, 16035958618284902179n, 12478481159592219522n, 10022474136428063862n, 5493207715531443249n, 12528092670535079827n, 16089881681269079869n, 15660115838168849784n, 15500666083158961933n, 9787572398855531115n, 9687916301974351208n, 12234465498569413894n, 7498209359040551106n, 15293081873211767368n, 149389661945913074n, 9558176170757354605n, 93368538716195671n, 11947720213446693256n, 4728396691822632493n, 14934650266808366570n, 5910495864778290617n, 9334156416755229106n, 8305745933913819539n, 11667695520944036383n, 1158810380537498616n, 14584619401180045478n, 15283571030954036982n, 18230774251475056848n, 9881091751837770420n, 11394233907171910530n, 6175682344898606512n, 14242792383964888162n, 16942974967978033949n, 17803490479956110203n, 11955346673117766628n, 11127181549972568877n, 5166248661484910190n, 13908976937465711096n, 11069496845283525642n, 17386221171832138870n, 13836871056604407053n, 10866388232395086794n, 4036358391950366504n, 13582985290493858492n, 14268820026792733938n, 16978731613117323115n, 17836025033490917422n, 10611707258198326947n, 8841672636718129437n, 13264634072747908684n, 6440404777470273892n, 16580792590934885855n, 8050505971837842365n, 10362995369334303659n, 11949095260039733334n, 12953744211667879574n, 10324683056622278764n, 16192180264584849468n, 3682481783923072647n, 10120112665365530917n, 11524923151806696212n, 12650140831706913647n, 571095884476206553n, 15812676039633642058n, 14548927910877421904n, 9882922524771026286n, 13704765962725776594n, 12353653155963782858n, 7907585416552444934n, 15442066444954728573n, 661109733835780360n, 9651291528096705358n, 2719036592861056677n, 12064114410120881697n, 12622167777931096654n, 15080143012651102122n, 1942651667131707105n, 9425089382906938826n, 5825843310384704845n, 11781361728633673532n, 16505676174835656864n, 14726702160792091916n, 2185351144835019464n, 18408377700990114895n, 2731688931043774330n, 11505236063118821809n, 8624834609543440812n, 14381545078898527261n, 15392729280356688919n, 17976931348623159077n, 5405853545163697437n, 11235582092889474423n, 5684501474941004850n, 14044477616111843029n, 2493940825248868159n, 17555597020139803786n, 7729112049988473103n, 10972248137587377366n, 9442381049670183593n, 13715310171984221708n, 2579604275232953683n, 17144137714980277135n, 3224505344041192104n, 10715086071862673209n, 8932844867666826921n, 13393857589828341511n, 15777742103010921555n, 16742321987285426889n, 15110491610336264040n, 10463951242053391806n, 2526528228819083169n, 13079939052566739757n, 12381532322878629770n, 16349923815708424697n, 1641857348316123500n, 10218702384817765435n, 12555375888766046947n, 12773377981022206794n, 11082533842530170780n, 15966722476277758493n, 4629795266307937667n, 9979201547673599058n, 5199465050656154994n, 12474001934591998822n, 15722703350174969551n, 15592502418239998528n, 10430007150863936130n, 9745314011399999080n, 6518754469289960081n, 12181642514249998850n, 8148443086612450102n, 15227053142812498563n, 962181821410786819n, 9516908214257811601n, 16742264702877599426n, 11896135267822264502n, 7092772823314835570n, 14870169084777830627n, 18089338065998320271n, 9293855677986144142n, 8999993282035256217n, 11617319597482680178n, 2026619565689294464n, 14521649496853350222n, 11756646493966393888n, 18152061871066687778n, 5472436080603216552n, 11345038669416679861n, 8031958568804398249n, 14181298336770849826n, 14651634229432885715n, 17726622920963562283n, 9091170749936331336n, 11079139325602226427n, 3376138709496513133n, 13848924157002783033n, 18055231442152805128n, 17311155196253478792n, 8733981247408842698n, 10819471997658424245n, 5458738279630526686n, 13524339997073030306n, 11435108867965546262n, 16905424996341287883n, 5070514048102157020n, 10565890622713304927n, 863228270850154185n, 13207363278391631158n, 14914093393844856443n, 16509204097989538948n, 9419244705451294746n, 10318252561243461842n, 15110399977761835024n, 12897815701554327303n, 9664627935347517973n, 16122269626942909129n, 7469098900757009562n, 10076418516839318205n, 16197401859041600736n, 12595523146049147757n, 6411694268519837208n, 15744403932561434696n, 12626303854077184414n, 9840252457850896685n, 7891439908798240259n, 12300315572313620856n, 14475985904425188227n, 15375394465392026070n, 18094982380531485284n, 9609621540870016294n, 6697677969404790399n, 12012026926087520367n, 17595469498610763806n, 15015033657609400459n, 17382650854836066854n, 9384396036005875287n, 8558313775058847832n, 11730495045007344109n, 6086206200396171886n, 14663118806259180136n, 12219443768922602761n, 18328898507823975170n, 15274304711153253452n, 11455561567389984481n, 14158126462898171311n, 14319451959237480602n, 3862600023340550427n, 17899314949046850752n, 14051622066030463842n, 11187071843154281720n, 8782263791269039901n, 13983839803942852150n, 10977829739086299876n, 17479799754928565188n, 4498915137003099037n, 10924874846830353242n, 12035193997481712706n, 13656093558537941553n, 5820620459997365075n, 17070116948172426941n, 11887461593424094248n, 10668823092607766838n, 9735506505103752857n, 13336028865759708548n, 2946011094524915263n, 16670036082199635685n, 3682513868156144079n, 10418772551374772303n, 4607414176811284001n, 13023465689218465379n, 1147581702586717097n, 16279332111523081723n, 15269535183515560084n, 10174582569701926077n, 7237616480483531100n, 12718228212127407596n, 13658706619031801779n, 15897785265159259495n, 17073383273789752224n, 9936115790724537184n, 17588393573759676996n, 12420144738405671481n, 3538747893490044629n, 15525180923007089351n, 9035120885289943691n, 9703238076879430844n, 12564479580947296663n, 12129047596099288555n, 15705599476184120828n, 15161309495124110694n, 15020313326802763131n, 9475818434452569184n, 4776009810824339053n, 11844773043065711480n, 5970012263530423816n, 14805966303832139350n, 7462515329413029771n, 9253728939895087094n, 52386062455755702n, 11567161174868858867n, 9288854614924470436n, 14458951468586073584n, 6999382250228200141n, 18073689335732591980n, 8749227812785250177n, 11296055834832869987n, 14691639419845557168n, 14120069793541087484n, 13752863256379558556n, 17650087241926359355n, 17191079070474448196n, 11031304526203974597n, 8438581409832836170n, 13789130657754968246n, 15159912780718433117n, 17236413322193710308n, 9726518939043265588n, 10772758326371068942n, 15302446373756816800n, 13465947907963836178n, 9904685930341245193n, 16832434884954795223n, 3157485376071780683n, 10520271803096747014n, 8890957387685944783n, 13150339753870933768n, 1890324697752655170n, 16437924692338667210n, 2362905872190818963n, 10273702932711667006n, 6088502188546649756n, 12842128665889583757n, 16833999772538088003n, 16052660832361979697n, 7207441660390446292n, 10032913020226237310n, 16033866083812498692n, 12541141275282796638n, 10818960567910847557n, 15676426594103495798n, 4300328673033783639n, 9797766621314684873n, 16522763475928278486n, 12247208276643356092n, 6818396289628184396n, 15309010345804195115n, 8522995362035230495n, 9568131466127621947n, 3021029092058325107n, 11960164332659527433n, 17611344420355070096n, 14950205415824409292n, 8179122470161673908n, 9343878384890255807n, 14335323580705822000n, 11679847981112819759n, 13307468457454889596n, 14599809976391024699n, 12022649553391224092n, 18249762470488780874n, 10416625923311642211n, 11406101544055488046n, 11122077220497164286n, 14257626930069360058n, 4679224488766679549n, 17822033662586700072n, 15072402647813125244n, 11138771039116687545n, 9420251654883203278n, 13923463798895859431n, 16387000587031392001n, 17404329748619824289n, 15872064715361852097n, 10877706092887390181n, 3002511419460075705n, 13597132616109237726n, 8364825292752482535n, 16996415770136547158n, 1232659579085827361n, 10622759856335341973n, 14605470292210805812n, 13278449820419177467n, 4421779809981343554n, 16598062275523971834n, 915538744049291538n, 10373788922202482396n, 5183897733458195115n, 12967236152753102995n, 6479872166822743894n, 16209045190941378744n, 3488154190101041964n, 10130653244338361715n, 2180096368813151227n, 12663316555422952143n, 16560178516298602746n, 15829145694278690179n, 16088537126945865529n, 9893216058924181362n, 7749492695127472003n, 12366520073655226703n, 463493832054564196n, 15458150092069033378n, 14414425345350368957n, 9661343807543145861n, 13620701859271368502n, 12076679759428932327n, 3190819268807046916n, 15095849699286165408n, 17823582141290972357n, 9434906062053853380n, 11139738838306857723n, 11793632577567316725n, 13924673547883572154n, 14742040721959145907n, 3570783879572301480n, 18427550902448932383n, 18298537904747540562n, 11517219314030582739n, 18354115218108294707n, 14396524142538228424n, 18330958004207980480n, 17995655178172785531n, 4466953431550423984n, 11247284486357990957n, 486002885505321038n, 14059105607947488696n, 5219189625309039202n, 17573882009934360870n, 6523987031636299002n, 10983676256208975543n, 17912549950054850588n, 13729595320261219429n, 17779001419141175331n, 17161994150326524287n, 8388693718644305452n, 10726246343954077679n, 12160462601793772764n, 13407807929942597099n, 10588892233814828051n, 16759759912428246374n, 8624429273841147159n, 10474849945267653984n, 778582277723329070n, 13093562431584567480n, 973227847154161338n, 16366953039480709350n, 1216534808942701673n, 10229345649675443343n, 14595392310871352257n, 12786682062094304179n, 13632554370161802418n, 15983352577617880224n, 12429006944274865118n, 9989595361011175140n, 7768129340171790699n, 12486994201263968925n, 9710161675214738374n, 15608742751579961156n, 16749388112445810871n, 9755464219737475723n, 1244995533423855986n, 12194330274671844653n, 15391302472061983695n, 15242912843339805817n, 5404070034795315907n, 9526820527087378635n, 14906758817815542202n, 11908525658859223294n, 14021762503842039848n, 14885657073574029118n, 8303831092947774002n, 9303535670983768199n, 578208414664970847n, 11629419588729710248n, 14557818573613377271n, 14536774485912137810n, 18197273217016721589n, 18170968107390172263n, 13523219484416126178n, 11356855067118857664n, 15369541205401160717n, 14196068833898572081n, 765182433041899281n, 17745086042373215101n, 5568164059729762005n, 11090678776483259438n, 5785945546544795205n, 13863348470604074297n, 16455803970035769814n, 17329185588255092872n, 6734696907262548556n, 10830740992659433045n, 4209185567039092847n, 13538426240824291306n, 9873167977226253963n, 16923032801030364133n, 3118087934678041646n, 10576895500643977583n, 4254647968387469981n, 13221119375804971979n, 706623942056949572n, 16526399219756214973n, 14718337982853350677n, 10328999512347634358n, 11504804248497038125n, 12911249390434542948n, 5157633273766521849n, 16139061738043178685n, 6447041592208152311n, 10086913586276986678n, 6335244004343789146n, 12608641982846233347n, 17142427042284512241n, 15760802478557791684n, 16816347784428252397n, 9850501549098619803n, 1286845328412881940n, 12313126936373274753n, 15443614715798266137n, 15391408670466593442n, 5469460339465668959n, 9619630419041620901n, 8030098730593431003n, 12024538023802026126n, 14649309431669176658n, 15030672529752532658n, 9088264752731695015n, 9394170331095332911n, 10291851488884697288n, 11742712913869166139n, 8253128342678483706n, 14678391142336457674n, 5704724409920716729n, 18347988927920572092n, 16354277549255671720n, 11467493079950357558n, 998051431430019017n, 14334366349937946947n, 10470936326142299579n, 17917957937422433684n, 8476984389250486570n, 11198723710889021052n, 14521487280136329914n, 13998404638611276315n, 18151859100170412392n, 17498005798264095394n, 18078137856785627587n, 10936253623915059621n, 15910522178918405146n, 13670317029893824527n, 6053094668365842720n, 17087896287367280659n, 2954682317029915496n, 10679935179604550411n, 17987577512639554849n, 13349918974505688014n, 17872785872372055657n, 16687398718132110018n, 13117610303610293764n, 10429624198832568761n, 12810192458183821506n, 13037030248540710952n, 2177682517447613171n, 16296287810675888690n, 2722103146809516464n, 10185179881672430431n, 6313000485183335694n, 12731474852090538039n, 3279564588051781713n, 15914343565113172548n, 17934513790346890853n, 9946464728195732843n, 1985699082112030975n, 12433080910244666053n, 16317181907922202431n, 15541351137805832567n, 6561419329620589327n, 9713344461128645354n, 11018416108653950185n, 12141680576410806693n, 4549648098962661924n, 15177100720513508366n, 10298746142130715309n, 9485687950320942729n, 1825030320404309164n, 11857109937901178411n, 6892973918932774359n, 14821387422376473014n, 4004531380238580045n, 9263367138985295633n, 16337890167931276240n, 11579208923731619542n, 6587304654631931588n, 14474011154664524427n, 17457502855144690293n, 18092513943330655534n, 17210192550503474962n, 11307821214581659709n, 6144684325637283947n, 14134776518227074636n, 12292541425473992838n, 17668470647783843295n, 15365676781842491048n, 11042794154864902059n, 16521077016292638761n, 13803492693581127574n, 16039660251938410547n, 17254365866976409468n, 10826203278068237376n, 10783978666860255917n, 15989749085647424168n, 13479973333575319897n, 6152128301777116498n, 16849966666969149871n, 12301846395648783526n, 10531229166855718669n, 14606183024921571560n, 13164036458569648337n, 4422670725869800738n, 16455045573212060421n, 10140024425764638826n, 10284403483257537763n, 8643358275316593218n, 12855504354071922204n, 6192511825718353619n, 16069380442589902755n, 7740639782147942024n, 10043362776618689222n, 2532056854628769813n, 12554203470773361527n, 12388443105140738074n, 15692754338466701909n, 10873867862998534689n, 9807971461541688693n, 9102010423587778132n, 12259964326927110866n, 15989199047912110569n, 15324955408658888583n, 10763126773035362404n, 9578097130411805364n, 13644483260788183358n, 11972621413014756705n, 17055604075985229198n, 14965776766268445882n, 7484447039699372786n, 9353610478917778676n, 9289465418239495895n, 11692013098647223345n, 11611831772799369869n, 14615016373309029182n, 679731660717048624n, 18268770466636286477n, 10073036612751086588n, 11417981541647679048n, 8601490892183123069n, 14272476927059598810n, 10751863615228903837n, 17840596158824498513n, 4216457482181353988n, 11150372599265311570n, 14164500972431816002n, 13937965749081639463n, 8482254178684994195n, 17422457186352049329n, 5991131704928854840n, 10889035741470030830n, 15273672361649004035n, 13611294676837538538n, 9868718415206479236n, 17014118346046923173n, 3112525982153323237n, 10633823966279326983n, 4251171748059520975n, 13292279957849158729n, 702278666647013314n, 16615349947311448411n, 5489534351736154547n, 10384593717069655257n, 1125115960621402640n, 12980742146337069071n, 6018080969204141204n, 16225927682921336339n, 2910915193077788601n, 10141204801825835211n, 17960223060169475539n, 12676506002282294014n, 17838592806784456520n, 15845632502852867518n, 13074868971625794843n, 9903520314283042199n, 3560107088838733872n, 12379400392853802748n, 18285191916330581053n, 15474250491067253436n, 4409745821703674700n, 9671406556917033397n, 11979463175419572495n, 12089258196146291747n, 1139270913992301907n, 15111572745182864683n, 15259146697772541096n, 9444732965739290427n, 7231123676894144233n, 11805916207174113034n, 4427218577690292387n, 14757395258967641292n, 14757395258967641292n, 9223372036854775808n, 0n, 11529215046068469760n, 0n, 14411518807585587200n, 0n, 18014398509481984000n, 0n, 11258999068426240000n, 0n, 14073748835532800000n, 0n, 17592186044416000000n, 0n, 10995116277760000000n, 0n, 13743895347200000000n, 0n, 17179869184000000000n, 0n, 10737418240000000000n, 0n, 13421772800000000000n, 0n, 16777216000000000000n, 0n, 10485760000000000000n, 0n, 13107200000000000000n, 0n, 16384000000000000000n, 0n, 10240000000000000000n, 0n, 12800000000000000000n, 0n, 16000000000000000000n, 0n, 10000000000000000000n, 0n, 12500000000000000000n, 0n, 15625000000000000000n, 0n, 9765625000000000000n, 0n, 12207031250000000000n, 0n, 15258789062500000000n, 0n, 9536743164062500000n, 0n, 11920928955078125000n, 0n, 14901161193847656250n, 0n, 9313225746154785156n, 4611686018427387904n, 11641532182693481445n, 5764607523034234880n, 14551915228366851806n, 11817445422220181504n, 18189894035458564758n, 5548434740920451072n, 11368683772161602973n, 17302829768357445632n, 14210854715202003717n, 7793479155164643328n, 17763568394002504646n, 14353534962383192064n, 11102230246251565404n, 4359273333062107136n, 13877787807814456755n, 5449091666327633920n, 17347234759768070944n, 2199678564482154496n, 10842021724855044340n, 1374799102801346560n, 13552527156068805425n, 1718498878501683200n, 16940658945086006781n, 6759809616554491904n, 10587911840678754238n, 6530724019560251392n, 13234889800848442797n, 17386777061305090048n, 16543612251060553497n, 7898413271349198848n, 10339757656912845935n, 16465723340661719040n, 12924697071141057419n, 15970468157399760896n, 16155871338926321774n, 15351399178322313216n, 10097419586828951109n, 4982938468024057856n, 12621774483536188886n, 10840359103457460224n, 15777218104420236108n, 4327076842467049472n, 9860761315262647567n, 11927795063396681728n, 12325951644078309459n, 10298057810818464256n, 15407439555097886824n, 8260886245095692416n, 9629649721936179265n, 5163053903184807760n, 12037062152420224081n, 11065503397408397604n, 15046327690525280101n, 18443565265187884909n, 9403954806578300063n, 13833071299956122020n, 11754943508222875079n, 12679653106517764621n, 14693679385278593849n, 11237880364719817872n, 18367099231598242312n, 212292400617608628n, 11479437019748901445n, 132682750386005392n, 14349296274686126806n, 4777539456409894645n, 17936620343357658507n, 15195296357367144114n, 11210387714598536567n, 7191217214140771119n, 14012984643248170709n, 4377335499248575995n, 17516230804060213386n, 10083355392488107898n, 10947644252537633366n, 10913783138732455340n, 13684555315672041708n, 4418856886560793367n, 17105694144590052135n, 5523571108200991709n, 10691058840368782584n, 10369760970266701674n, 13363823550460978230n, 12962201212833377092n, 16704779438076222788n, 6979379479186945558n, 10440487148797639242n, 13585484211346616781n, 13050608935997049053n, 7758483227328495169n, 16313261169996311316n, 14309790052588006865n, 10195788231247694572n, 18166990819722280098n, 12744735289059618216n, 4261994450943298507n, 15930919111324522770n, 5327493063679123134n, 9956824444577826731n, 7941369183226839863n, 12446030555722283414n, 5315025460606161924n, 15557538194652854267n, 15867153862612478214n, 9723461371658033917n, 7611128154919104931n, 12154326714572542396n, 14125596212076269068n, 15192908393215677995n, 17656995265095336336n, 9495567745759798747n, 8729779031470891258n, 11869459682199748434n, 6300537770911226168n, 14836824602749685542n, 17099044250493808518n, 9273015376718553464n, 6075216638131242420n, 11591269220898191830n, 7594020797664053025n, 14489086526122739788n, 269153960225290473n, 18111358157653424735n, 336442450281613091n, 11319598848533390459n, 7127805559067090038n, 14149498560666738074n, 4298070930406474644n, 17686873200833422592n, 14595960699862869113n, 11054295750520889120n, 9122475437414293195n, 13817869688151111400n, 11403094296767866494n, 17272337110188889250n, 14253867870959833118n, 10795210693868055781n, 13520353437777283602n, 13494013367335069727n, 3065383741939440791n, 16867516709168837158n, 17666787732706464701n, 10542197943230523224n, 6430056314514152534n, 13177747429038154030n, 8037570393142690668n, 16472184286297692538n, 823590954573587527n, 10295115178936057836n, 5126430365035880108n, 12868893973670072295n, 6408037956294850135n, 16086117467087590369n, 3398361426941174765n, 10053823416929743980n, 13653190937906703988n, 12567279271162179975n, 17066488672383379985n, 15709099088952724969n, 16721424822051837077n, 9818186930595453106n, 3533361486141316317n, 12272733663244316382n, 13640073894531421205n, 15340917079055395478n, 7826720331309500698n, 9588073174409622174n, 280014188641050032n, 11985091468012027717n, 9573389772656088348n, 14981364335015034646n, 16578423234247498339n, 9363352709384396654n, 5749828502977298558n, 11704190886730495817n, 16410657665576399005n, 14630238608413119772n, 6678264026688335045n, 18287798260516399715n, 8347830033360418806n, 11429873912822749822n, 2911550761636567802n, 14287342391028437277n, 12862810488900485560n, 17859177988785546597n, 2243455055843443238n, 11161986242990966623n, 3708002419115845976n, 13952482803738708279n, 23317005467419566n, 17440603504673385348n, 13864204312116438170n, 10900377190420865842n, 17888499731927549664n, 13625471488026082303n, 13137252628054661272n, 17031839360032602879n, 11809879766640938686n, 10644899600020376799n, 14298703881791668535n, 13306124500025470999n, 13261693833812197764n, 16632655625031838749n, 11965431273837859301n, 10395409765644899218n, 9784237555362356015n, 12994262207056124023n, 3006924907348169211n, 16242827758820155028n, 17593714189467375226n, 10151767349262596893n, 1772699331562333708n, 12689709186578246116n, 6827560182880305039n, 15862136483222807645n, 8534450228600381299n, 9913835302014254778n, 7639874402088932264n, 12392294127517818473n, 326470965756389522n, 15490367659397273091n, 5019774725622874806n, 9681479787123295682n, 831516194300602802n, 12101849733904119602n, 10262767279730529310n, 15127312167380149503n, 3605087062808385830n, 9454570104612593439n, 9170708441896323000n, 11818212630765741799n, 6851699533943015846n, 14772765788457177249n, 3952938399001381903n, 9232978617785735780n, 13999801545444333449n, 11541223272232169725n, 17499751931805416812n, 14426529090290212157n, 8039631859474607303n, 18033161362862765196n, 14661225842770647033n, 11270725851789228247n, 18386638188586430203n, 14088407314736535309n, 18371611717305649850n, 17610509143420669137n, 9129456591349898601n, 11006568214637918210n, 17235125415662156385n, 13758210268297397763n, 12320534732722919674n, 17197762835371747204n, 10788982397476261688n, 10748601772107342002n, 15966486035277439363n, 13435752215134177503n, 10734735507242023396n, 16794690268917721879n, 8806733365625141341n, 10496681418073576174n, 12421737381156795194n, 13120851772591970218n, 6303799689591218185n, 16401064715739962772n, 17103121648843798539n, 10250665447337476733n, 1466078993672598279n, 12813331809171845916n, 6444284760518135752n, 16016664761464807395n, 8055355950647669691n, 10010415475915504622n, 2728754459941099604n, 12513019344894380777n, 12634315111781150314n, 15641274181117975972n, 1957835834444274180n, 9775796363198734982n, 10447019433382447170n, 12219745453998418728n, 3835402254873283155n, 15274681817498023410n, 4794252818591603944n, 9546676135936264631n, 7608094030047140369n, 11933345169920330789n, 4898431519131537557n, 14916681462400413486n, 10734725417341809851n, 9322925914000258429n, 2097517367411243253n, 11653657392500323036n, 7233582727691441970n, 14567071740625403795n, 9041978409614302462n, 18208839675781754744n, 6690786993590490174n, 11380524797363596715n, 4181741870994056359n, 14225655996704495894n, 615491320315182544n, 17782069995880619867n, 9992736187248753989n, 11113793747425387417n, 3939617107816777291n, 13892242184281734271n, 9536207403198359517n, 17365302730352167839n, 7308573235570561493n, 10853314206470104899n, 11485387299872682789n, 13566642758087631124n, 9745048106413465582n, 16958303447609538905n, 12181310133016831978n, 10598939654755961816n, 695789805494438130n, 13248674568444952270n, 869737256868047663n, 16560843210556190337n, 10310543607939835386n, 10350527006597618960n, 17973304801030866876n, 12938158758247023701n, 4019886927579031980n, 16172698447808779626n, 9636544677901177879n, 10107936529880487266n, 10634526442115624078n, 12634920662350609083n, 4069786015789754290n, 15793650827938261354n, 475546501309804958n, 9871031767461413346n, 4908902581746016003n, 12338789709326766682n, 15359500264037295811n, 15423487136658458353n, 9976003293191843956n, 9639679460411536470n, 17764217104313372233n, 12049599325514420588n, 12981899343536939483n, 15061999156893025735n, 16227374179421174354n, 9413749473058141084n, 17059637889779315827n, 11767186841322676356n, 2877803288514593168n, 14708983551653345445n, 3597254110643241460n, 18386229439566681806n, 9108253656731439729n, 11491393399729176129n, 1080972517029761926n, 14364241749661470161n, 5962901664714590312n, 17955302187076837701n, 12065313099320625794n, 11222063866923023563n, 9846663696289085073n, 14027579833653779454n, 7696643601933968437n, 17534474792067224318n, 397432465562684739n, 10959046745042015198n, 14083453346258841674n, 13698808431302518998n, 8380944645968776284n, 17123510539128148748n, 1252808770606194547n, 10702194086955092967n, 10006377518483647400n, 13377742608693866209n, 7896285879677171346n, 16722178260867332761n, 14482043368023852087n, 10451361413042082976n, 2133748077373825698n, 13064201766302603720n, 2667185096717282123n, 16330252207878254650n, 3333981370896602653n, 10206407629923909156n, 6695424375237764562n, 12758009537404886445n, 8369280469047205703n, 15947511921756108056n, 15073286604736395033n, 9967194951097567535n, 9420804127960246895n, 12458993688871959419n, 7164319141522920715n, 15573742111089949274n, 4343712908476262990n, 9733588819431218296n, 7326506586225052273n, 12166986024289022870n, 9158133232781315341n, 15208732530361278588n, 2224294504121868368n, 9505457831475799117n, 10613556101930943538n, 11881822289344748896n, 17878631145841067327n, 14852277861680936121n, 3901544858591782542n, 9282673663550585075n, 13967680582688333849n, 11603342079438231344n, 12847914709933029407n, 14504177599297789180n, 16059893387416286759n, 18130221999122236476n, 1628122660560806833n, 11331388749451397797n, 10240948699705280078n, 14164235936814247246n, 17412871893058988002n, 17705294921017809058n, 12542717829468959195n, 11065809325636130661n, 12450884661845487401n, 13832261657045163327n, 1728547772024695539n, 17290327071306454158n, 15995742770313033136n, 10806454419566533849n, 5385653213018257806n, 13508068024458167311n, 11343752534700210161n, 16885085030572709139n, 9568004649947874797n, 10553178144107943212n, 3674159897003727796n, 13191472680134929015n, 4592699871254659745n, 16489340850168661269n, 1129188820640936778n, 10305838031355413293n, 3011586022114279438n, 12882297539194266616n, 8376168546070237202n, 16102871923992833270n, 10470210682587796502n, 10064294952495520794n, 1932195658189984910n, 12580368690619400992n, 11638616609592256945n, 15725460863274251240n, 14548270761990321182n, 9828413039546407025n, 9092669226243950738n, 12285516299433008781n, 15977522551232326327n, 15356895374291260977n, 6136845133758244197n, 9598059608932038110n, 15364743254667372383n, 11997574511165047638n, 9982557031479439671n, 14996968138956309548n, 3254824252494523781n, 9373105086847693467n, 11257637194663853171n, 11716381358559616834n, 9460360474902428559n, 14645476698199521043n, 2602078556773259891n, 18306845872749401303n, 17087656251248738576n, 11441778670468375814n, 17597314184671543466n, 14302223338085469768n, 12773270693984653525n, 17877779172606837210n, 15966588367480816906n, 11173611982879273256n, 14590803748102898470n, 13967014978599091570n, 18238504685128623088n, 17458768723248864463n, 13574758819556003052n, 10911730452030540289n, 15401753289863583763n, 13639663065038175362n, 5417133557047315992n, 17049578831297719202n, 15994788983163920798n, 10655986769561074501n, 14608429132904838403n, 13319983461951343127n, 4425478360848884291n, 16649979327439178909n, 920161932633717460n, 10406237079649486818n, 2880944217109767365n, 13007796349561858522n, 12824552308241985014n, 16259745436952323153n, 6807318348447705459n, 10162340898095201970n, 15783789013848285672n, 12702926122619002463n, 10506364230455581282n, 15878657653273753079n, 8521269269642088699n, 9924161033296095674n, 12243322321167387293n, 12405201291620119593n, 6080780864604458308n, 15506501614525149491n, 12212662099182960789n, 9691563509078218432n, 5327070802775656541n, 12114454386347773040n, 6658838503469570676n, 15143067982934716300n, 8323548129336963345n, 9464417489334197687n, 14425589617690377899n, 11830521861667747109n, 13420301003685584469n, 14788152327084683887n, 2940318199324816875n, 9242595204427927429n, 8755227902219092403n, 11553244005534909286n, 15555720896201253407n, 14441555006918636608n, 10221279083396790951n, 18051943758648295760n, 12776598854245988689n, 11282464849155184850n, 7985374283903742931n, 14103081061443981063n, 758345818024902856n, 17628851326804976328n, 14782990327813292282n, 11018032079253110205n, 9239368954883307676n, 13772540099066387756n, 16160897212031522499n, 17215675123832984696n, 1754377441329851508n, 10759796952395615435n, 1096485900831157192n, 13449746190494519293n, 15205665431321110202n, 16812182738118149117n, 5172023733869224041n, 10507614211323843198n, 5538357842881958977n, 13134517764154803997n, 16146319340457224530n, 16418147205193504997n, 6347841120289366950n, 10261342003245940623n, 6273243709394548296n, 12826677504057425779n, 3229868618315797466n, 16033346880071782223n, 17872393828176910545n, 10020841800044863889n, 18087775170251650946n, 12526052250056079862n, 8774660907532399971n, 15657565312570099828n, 1744954097560724156n, 9785978320356312392n, 10313968347830228405n, 12232472900445390490n, 12892460434787785506n, 15290591125556738113n, 6892203506629956075n, 9556619453472961320n, 15836842237712192307n, 11945774316841201651n, 1349308723430688768n, 14932217896051502063n, 15521693959570524672n, 9332636185032188789n, 16618587752372659776n, 11665795231290235987n, 6938176635183661008n, 14582244039112794984n, 4061034775552188356n, 18227805048890993730n, 5076293469440235445n, 11392378155556871081n, 7784369436827535057n, 14240472694446088851n, 14342147814461806725n, 17800590868057611064n, 13315998749649870503n, 11125369292536006915n, 8322499218531169064n, 13906711615670008644n, 5791438004736573426n, 17383389519587510805n, 7239297505920716783n, 10864618449742194253n, 6830403950414141941n, 13580773062177742816n, 13149690956445065330n, 16975966327722178520n, 16437113695556331663n, 10609978954826361575n, 10273196059722707289n, 13262473693532951969n, 8229809056225996208n, 16578092116916189961n, 14898947338709883164n, 10361307573072618726n, 2394313059052595121n, 12951634466340773407n, 12216263360670519709n, 16189543082925966759n, 10658643182410761733n, 10118464426828729224n, 13579181016647807939n, 12648080533535911530n, 16973976270809759924n, 15810100666919889413n, 11994098301657424097n, 9881312916824930883n, 9802154447749584012n, 12351641146031163604n, 7641007041259592112n, 15439551432538954505n, 9551258801574490140n, 9649719645336846565n, 17498751797052526097n, 12062149556671058207n, 8038381691033493909n, 15077686945838822759n, 5436291095364479483n];
var _M0FPC28internal7strconv12double__info = new _M0TPC28internal7strconv9FloatInfo(52, 11, -1023);
var _M0FPC28internal7strconv25min__exponent__fast__path = 18446744073709551594n;
var _M0FPC28internal7strconv25max__exponent__fast__path = 22n;
var _M0FPC28internal7strconv36max__exponent__disguised__fast__path = 37n;
var _M0FPC28internal7strconv25max__mantissa__fast__path = 9007199254740992n;
var _M0FPC28internal7strconv6powtab = [1, 3, 6, 9, 13, 16, 19, 23, 26, 29, 33, 36, 39, 43, 46, 49, 53, 56, 59];
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1220 = { _0: 0, _1: "" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1221 = { _0: 1, _1: "5" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1222 = { _0: 1, _1: "25" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1223 = { _0: 1, _1: "125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1224 = { _0: 2, _1: "625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1225 = { _0: 2, _1: "3125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1226 = { _0: 2, _1: "15625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1227 = { _0: 3, _1: "78125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1228 = { _0: 3, _1: "390625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1229 = { _0: 3, _1: "1953125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1230 = { _0: 4, _1: "9765625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1231 = { _0: 4, _1: "48828125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1232 = { _0: 4, _1: "244140625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1233 = { _0: 4, _1: "1220703125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1234 = { _0: 5, _1: "6103515625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1235 = { _0: 5, _1: "30517578125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1236 = { _0: 5, _1: "152587890625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1237 = { _0: 6, _1: "762939453125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1238 = { _0: 6, _1: "3814697265625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1239 = { _0: 6, _1: "19073486328125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1240 = { _0: 7, _1: "95367431640625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1241 = { _0: 7, _1: "476837158203125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1242 = { _0: 7, _1: "2384185791015625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1243 = { _0: 7, _1: "11920928955078125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1244 = { _0: 8, _1: "59604644775390625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1245 = { _0: 8, _1: "298023223876953125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1246 = { _0: 8, _1: "1490116119384765625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1247 = { _0: 9, _1: "7450580596923828125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1248 = { _0: 9, _1: "37252902984619140625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1249 = { _0: 9, _1: "186264514923095703125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1250 = { _0: 10, _1: "931322574615478515625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1251 = { _0: 10, _1: "4656612873077392578125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1252 = { _0: 10, _1: "23283064365386962890625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1253 = { _0: 10, _1: "116415321826934814453125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1254 = { _0: 11, _1: "582076609134674072265625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1255 = { _0: 11, _1: "2910383045673370361328125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1256 = { _0: 11, _1: "14551915228366851806640625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1257 = { _0: 12, _1: "72759576141834259033203125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1258 = { _0: 12, _1: "363797880709171295166015625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1259 = { _0: 12, _1: "1818989403545856475830078125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1260 = { _0: 13, _1: "9094947017729282379150390625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1261 = { _0: 13, _1: "45474735088646411895751953125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1262 = { _0: 13, _1: "227373675443232059478759765625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1263 = { _0: 13, _1: "1136868377216160297393798828125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1264 = { _0: 14, _1: "5684341886080801486968994140625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1265 = { _0: 14, _1: "28421709430404007434844970703125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1266 = { _0: 14, _1: "142108547152020037174224853515625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1267 = { _0: 15, _1: "710542735760100185871124267578125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1268 = { _0: 15, _1: "3552713678800500929355621337890625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1269 = { _0: 15, _1: "17763568394002504646778106689453125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1270 = { _0: 16, _1: "88817841970012523233890533447265625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1271 = { _0: 16, _1: "444089209850062616169452667236328125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1272 = { _0: 16, _1: "2220446049250313080847263336181640625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1273 = { _0: 16, _1: "11102230246251565404236316680908203125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1274 = { _0: 17, _1: "55511151231257827021181583404541015625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1275 = { _0: 17, _1: "277555756156289135105907917022705078125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1276 = { _0: 17, _1: "1387778780781445675529539585113525390625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1277 = { _0: 18, _1: "6938893903907228377647697925567626953125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1278 = { _0: 18, _1: "34694469519536141888238489627838134765625" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1279 = { _0: 18, _1: "173472347597680709441192448139190673828125" };
var _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1280 = { _0: 19, _1: "867361737988403547205962240695953369140625" };
var _M0FPC28internal7strconv19left__shift__cheats = [_M0FPC28internal7strconv19left__shift__cheatsN5tupleS1220, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1221, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1222, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1223, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1224, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1225, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1226, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1227, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1228, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1229, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1230, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1231, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1232, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1233, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1234, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1235, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1236, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1237, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1238, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1239, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1240, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1241, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1242, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1243, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1244, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1245, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1246, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1247, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1248, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1249, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1250, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1251, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1252, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1253, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1254, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1255, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1256, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1257, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1258, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1259, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1260, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1261, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1262, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1263, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1264, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1265, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1266, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1267, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1268, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1269, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1270, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1271, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1272, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1273, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1274, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1275, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1276, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1277, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1278, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1279, _M0FPC28internal7strconv19left__shift__cheatsN5tupleS1280];
var _M0FPC28internal7strconv10int__pow10 = [1n, 10n, 100n, 1000n, 10000n, 100000n, 1000000n, 10000000n, 100000000n, 1000000000n, 10000000000n, 100000000000n, 1000000000000n, 10000000000000n, 100000000000000n, 1000000000000000n];
var _M0FPC28internal7strconv5table = [1, 10, 100, 1000, 10000, 100000, 1000000, 10000000, 100000000, 1000000000, 10000000000, 100000000000, 1e+012, 1e+013, 1e+014, 1e+015, 1e+016, 1e+017, 1e+018, 1e+019, 1e+020, 1e+021, 1e+022, 0, 0, 0, 0, 0, 0, 0, 0, 0];
var _M0FPC28internal7strconv12checked__mulN6constrS1478 = 0n;
var _M0FPC14json4null = _M0DTPC14json4Json4Null__;
var _M0FPC14json17int__pow10__table = [1n, 10n, 100n, 1000n, 10000n, 100000n, 1000000n, 10000000n, 100000000n, 1000000000n, 10000000000n, 100000000000n, 1000000000000n, 10000000000000n, 100000000000000n, 1000000000000000n];
var _M0FPC14json12pow10__table = [1, 10, 100, 1000, 10000, 100000, 1000000, 10000000, 100000000, 1000000000, 10000000000, 100000000000, 1e+012, 1e+013, 1e+014, 1e+015, 1e+016, 1e+017, 1e+018, 1e+019, 1e+020, 1e+021, 1e+022, 0, 0, 0, 0, 0, 0, 0, 0, 0];
var _M0FPC14json12checked__mulN6constrS1827 = 0n;
var _M0FP215Sam_2dHui_2ddot9moon_2dzk7fr__inv = 14042775128853446655n;
var _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(4891460686036598785n, 2896914383306846353n, 13281191951274694749n, 3486998266802970665n);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk7fp__inv = 9786893198990664585n;
var _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp__modulus = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(4332616871279656263n, 10917124144477883021n, 13281191951274694749n, 3486998266802970665n);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk5bn__x = 4965661367192848881n;
var _M0FP215Sam_2dHui_2ddot9moon_2dzk5fp__r = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(15230403791020821917n, 754611498739239741n, 7381016538464732716n, 1011752739694698287n);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk12fp__minus__2 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(4332616871279656261n, 10917124144477883021n, 13281191951274694749n, 3486998266802970665n);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14ate__loop__naf = [0, -1, 0, 1, 0, 0, 0, -1, 0, -1, 0, 0, 0, -1, 0, 1, 0, -1, 0, 0, -1, 0, 0, 0, 0, 0, 1, 0, 0, -1, 0, 1, 0, 0, -1, 0, 0, 0, 0, -1, 0, 1, 0, 0, 0, -1, 0, -1, 0, 0, 1, 0, 0, 0, -1, 0, 0, -1, 0, 1, 0, 1, 0, 0, 0];
var _M0FP215Sam_2dHui_2ddot9moon_2dzk6fp__r2 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(17522657719365597833n, 13107472804851548667n, 5164255478447964150n, 493319470278259999n);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk6fr__r2 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(1997599621687373223n, 6052339484930628067n, 10108755138030829701n, 150537098327114917n);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk5fr__r = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(12436184717236109307n, 3962172157175319849n, 7381016538464732718n, 1011752739694698287n);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk23mimc7__round__constants = [0n, 1885667171979194497n, 3115450110225449362n, 4345233048204317347n, 5575015917732144052n, 6804781263793403077n, 8030060602413336022n, 8106922036053792487n, 9336704974301095928n, 10566487912548399113n];
var _M0FP215Sam_2dHui_2ddot9moon_2dzk12fr__minus__2 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(4891460686036598783n, 2896914383306846353n, 13281191951274694749n, 3486998266802970665n);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk19fr__omega__28__mont = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(7164790868263648668n, 11685701338293206998n, 6216421865291908056n, 1756667274303109607n);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14mul__u64__wideN4maskS2348 = 4294967295n;
var _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563oneN6recordS2526 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(1n, 0n, 0n, 0n);
var _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2564zeroN6recordS2573 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(0n, 0n, 0n, 0n);
var _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3oneN6recordS2855 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(_M0FP215Sam_2dHui_2ddot9moon_2dzk5fp__r);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob3__w = new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(3914496794763385213n, 790120733010914719n, 7322192392869644725n, 581366264293887267n)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(12817045492518885689n, 4440270538777280383n, 11178533038884588256n, 2767537931541304486n)));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob1__w = new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(12653890742059813127n, 14585784200204367754n, 1278438861261381767n, 212598772761311868n)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(11683091849979440498n, 14992204589386555739n, 15866167890766973222n, 1200023580730561873n)));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob2__c2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(8183898218631979349n, 12014359695528440611n, 12263358156045030468n, 3187210487005268291n));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob1__c1 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(13075984984163199792n, 3782902503040509012n, 8791150885551868305n, 1825854335138010348n)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(7963664994991228759n, 12257807996192067905n, 13179524609921305146n, 2767831111890561987n)));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob1__c2 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(8314163329781907090n, 11942187022798819835n, 11282677263046157209n, 1576150870752482284n)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(6763840483288992073n, 7118829427391486816n, 4016233444936635065n, 2630958277570195709n)));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob2__c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(3697675806616062876n, 9065277094688085689n, 6918009208039626314n, 2775033306905974752n));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob3__c2 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(4938922280314430175n, 13823286637238282975n, 15589480384090068090n, 481952561930628184n)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(3105754162722846417n, 11647802298615474591n, 13057042392041828081n, 1660844386505564338n)));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob3__c1 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(14532872967180610477n, 12903226530429559474n, 1868623743233345524n, 2316889217940299650n)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(12447993766991532972n, 4121872836076202828n, 7630813605053367399n, 740282956577754197n)));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob2__w = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(14595462726357228530n, 17349508522658994025n, 1017833795229664280n, 299787779797702374n));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk5g2__b = new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(4321547867055981224n, 147241268046680925n, 2789960110459671136n, 2671978398120978541n)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(4100506350182530919n, 7345568344173317438n, 15513160039642431658n, 90557763186888013n)));
const _p = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3inv(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__u64(2n));
let _tmp;
if (_p === undefined) {
  _tmp = $panic();
} else {
  const _p$2 = _p;
  _tmp = _p$2;
}
var _M0FP215Sam_2dHui_2ddot9moon_2dzk10fp__inv__2 = _tmp;
var _M0FP215Sam_2dHui_2ddot9moon_2dzk12g2__frob2__x = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(3697675806616062876n, 9065277094688085689n, 6918009208039626314n, 2775033306905974752n));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk12g2__frob2__y = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(7548957153968385962n, 10162512645738643279n, 5900175412809962033n, 2475245527108272378n));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk12g2__frob1__y = new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(16482010305593259561n, 13488546290961988299n, 3578621962720924518n, 2681173117283399901n)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(11661927080404088775n, 553939530661941723n, 7860678177968807019n, 3208568454732775116n)));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk12g2__frob1__x = new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(13075984984163199792n, 3782902503040509012n, 8791150885551868305n, 1825854335138010348n)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(7963664994991228759n, 12257807996192067905n, 13179524609921305146n, 2767831111890561987n)));
var _M0FP215Sam_2dHui_2ddot9moon_2dzk5g1__b = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__u64(3n);
var _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_M0FP215Sam_2dHui_2ddot9moon_2dzk5fr__r);
var _M0FPB4seed = _M0FPB12random__seed();
var _M0MPC16string6String4trimN6recordS796 = new _M0TPC16string10StringView("\t\n\r ", 0, 4);
var _M0FPC28internal7strconv17parse__scientificN8exp__numS1350 = 0n;
var _M0FPC28internal7strconv20parse__int64_2einnerN6recordS1484 = new _M0TPC16string10StringView("", 0, 0);
var _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr15root__of__unityN6recordS3534 = new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_M0FP215Sam_2dHui_2ddot9moon_2dzk19fr__omega__28__mont);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__report__textN6recordS3301 = new _M0TPC16string10StringView(", ", 0, 2);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk24render__report__markdownN6recordS3307 = new _M0TPC16string10StringView(", ", 0, 2);
var _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__pairing__svgN5tupleS2652 = { _0: "e(alpha_1, beta_2)", _1: "VK trusted term", _2: "#a78bfa" };
var _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__hexN6recordS2727 = new _M0TPC16string10StringView("0x", 0, 2);
var _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__hexN6recordS2728 = new _M0TPC16string10StringView("0X", 0, 2);
var _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__strN6recordS2742 = new _M0TPC16string10StringView("0x", 0, 2);
var _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__strN6recordS2743 = new _M0TPC16string10StringView("0X", 0, 2);
var _M0FP315Sam_2dHui_2ddot9moon_2dzk3web20prove__circuit__jsonN6constrS3927 = 6506382401114949121n;
function _M0MPC16string10StringView12unsafe__view(self, start, end) {
  return new _M0TPC16string10StringView(self.str, self.start + start | 0, self.start + end | 0);
}
function _M0FPB13consume4__acc(acc, input) {
  const _p$2 = (acc >>> 0) + ((Math.imul(input, -1028477379) | 0) >>> 0) | 0;
  return Math.imul(_p$2 << 17 | (_p$2 >>> 15 | 0), 668265263) | 0;
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGcEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp$2 = 0;
    while (true) {
      const i = _tmp$2;
      if (i < len) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp$2 = len - 1 | 0;
    let _tmp$3 = len > 0;
    while (true) {
      const i = _tmp$2;
      const _more = _tmp$3;
      if (_more) {
        const _tmp$4 = dst_offset + i | 0;
        const _tmp$5 = src_offset + i | 0;
        if (_tmp$4 >>> 0 < dst.length) {
          dst[_tmp$4] = _tmp$5 >>> 0 < src.length ? src[_tmp$5] : $oob();
        } else {
          $oob();
        }
        _tmp$2 = i - 1 | 0;
        _tmp$3 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineEE(dst, dst_offset, src, src_offset, len) {
  if (dst === src && dst_offset < src_offset) {
    let _tmp$2 = 0;
    while (true) {
      const i = _tmp$2;
      if (i < len) {
        const _tmp$3 = dst_offset + i | 0;
        const _tmp$4 = src_offset + i | 0;
        if (_tmp$3 >>> 0 < dst.length) {
          dst[_tmp$3] = _tmp$4 >>> 0 < src.length ? src[_tmp$4] : $oob();
        } else {
          $oob();
        }
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        return;
      }
    }
  } else {
    let _tmp$2 = len - 1 | 0;
    let _tmp$3 = len > 0;
    while (true) {
      const i = _tmp$2;
      const _more = _tmp$3;
      if (_more) {
        const _tmp$4 = dst_offset + i | 0;
        const _tmp$5 = src_offset + i | 0;
        if (_tmp$4 >>> 0 < dst.length) {
          dst[_tmp$4] = _tmp$5 >>> 0 < src.length ? src[_tmp$5] : $oob();
        } else {
          $oob();
        }
        _tmp$2 = i - 1 | 0;
        _tmp$3 = i > 0;
        continue;
      } else {
        return;
      }
    }
  }
}
function _M0MPB18UninitializedArray12unsafe__blitGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray12unsafe__blitGcE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGcEE(dst, dst_offset, src, src_offset, len);
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB18UninitializedArray23unsafe__make__and__blitGcE(src, allocate_len, src_offset, dst_offset, blit_len) {
  const dst = new Array(allocate_len);
  _M0MPB18UninitializedArray12unsafe__blitGcE(dst, dst_offset, src, src_offset, blit_len);
  return dst;
}
function _M0MPB13StringBuilder13write__objectGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(self, obj) {
  _M0IP215Sam_2dHui_2ddot9moon_2dzk2FrPB4Show6output(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGRPC14json10ParseErrorE(self, obj) {
  _M0IPC14json10ParseErrorPB4Show6output(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGiE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGiE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGsE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGsE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGdE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGdE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGbE(self, obj) {
  _M0IP016_24default__implPB4Show6outputGbE(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB13StringBuilder13write__objectGRP215Sam_2dHui_2ddot9moon_2dzk2FpE(self, obj) {
  _M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB4Show6output(obj, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp$2;
  if (allocate_len >= 0) {
    let _tmp$3;
    if (len >= 0) {
      let _tmp$4;
      const _p$2 = src.length;
      if (src_offset >= 0 && src_offset <= (_p$2 - len | 0)) {
        _tmp$4 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$4 = false;
      }
      _tmp$3 = _tmp$4;
    } else {
      _tmp$3 = false;
    }
    _tmp$2 = _tmp$3;
  } else {
    _tmp$2 = false;
  }
  if (_tmp$2) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$3 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$4 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$5 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$6 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$6}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB18UninitializedArray23make__and__blit_2einnerGcE(src, allocate_len, len, src_offset, dst_offset) {
  let _tmp$2;
  if (allocate_len >= 0) {
    let _tmp$3;
    if (len >= 0) {
      let _tmp$4;
      const _p$2 = src.length;
      if (src_offset >= 0 && src_offset <= (_p$2 - len | 0)) {
        _tmp$4 = dst_offset >= 0 && dst_offset <= (allocate_len - len | 0);
      } else {
        _tmp$4 = false;
      }
      _tmp$3 = _tmp$4;
    } else {
      _tmp$3 = false;
    }
    _tmp$2 = _tmp$3;
  } else {
    _tmp$2 = false;
  }
  if (_tmp$2) {
    return _M0MPB18UninitializedArray23unsafe__make__and__blitGcE(src, allocate_len, src_offset, dst_offset, len);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "bounds check failed: allocate_len = ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, allocate_len);
    const _p$3 = ", src_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src_offset);
    const _p$4 = ", dst_offset = ";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, dst_offset);
    const _p$5 = ", len = ";
    _string_builder.val = `${_string_builder.val}${_p$5}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, len);
    const _p$6 = ", src.length = ";
    _string_builder.val = `${_string_builder.val}${_p$6}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, src.length);
    return $panic(_string_builder.val);
  }
}
function _M0MPB13StringBuilder21StringBuilder_2einner(capacity) {
  return capacity >= 0 ? new _M0TPB13StringBuilder("") : $panic("capacity must be non-negative");
}
function _M0IPB13StringBuilderPB6Logger11write__char(self, ch) {
  self.val = `${self.val}${String.fromCodePoint(ch)}`;
}
function _M0IPB13StringBuilderPB6Logger13write__string(self, str) {
  self.val = `${self.val}${str}`;
}
function _M0FPB32code__point__of__surrogate__pair(leading, trailing) {
  return (((Math.imul(leading - 55296 | 0, 1024) | 0) + trailing | 0) - 56320 | 0) + 65536 | 0;
}
function _M0MPC16string6String16unsafe__char__at(self, index) {
  const c1 = self.charCodeAt(index);
  if (c1 >= 55296 && c1 <= 56319) {
    const c2 = self.charCodeAt(index + 1 | 0);
    return _M0FPB32code__point__of__surrogate__pair(c1, c2);
  } else {
    return c1;
  }
}
function _M0MPC14byte4Byte7to__hexN14to__hex__digitS342(i) {
  if (i < 10) {
    const _p$2 = (i + 48 | 0) & 255;
    return _p$2;
  } else {
    const _p$2 = (i + 97 | 0) & 255;
    const _p$3 = (_p$2 - 10 | 0) & 255;
    return _p$3;
  }
}
function _M0MPC14byte4Byte7to__hex(b) {
  const _self = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB13StringBuilderPB6Logger11write__char(_self, _M0MPC14byte4Byte7to__hexN14to__hex__digitS342((b / 16 | 0) & 255));
  _M0IPB13StringBuilderPB6Logger11write__char(_self, _M0MPC14byte4Byte7to__hexN14to__hex__digitS342((b % 16 | 0) & 255));
  const _p$2 = _self;
  return _p$2.val;
}
function _M0MPC16string10StringView21clamped__view_2einner(self, start, end) {
  const len = self.end - self.start | 0;
  const str = self.str;
  const base = self.start;
  let lo;
  if (start <= 0) {
    lo = 0;
  } else {
    if (start >= len) {
      lo = len;
    } else {
      let _tmp$2;
      const _p$2 = str.charCodeAt(base + start | 0);
      if (_p$2 >= 56320 && _p$2 <= 57343) {
        const _p$3 = str.charCodeAt((base + start | 0) - 1 | 0);
        _tmp$2 = _p$3 >= 55296 && _p$3 <= 56319;
      } else {
        _tmp$2 = false;
      }
      if (_tmp$2) {
        lo = start + 1 | 0;
      } else {
        lo = start;
      }
    }
  }
  let hi;
  if (end === undefined) {
    hi = len;
  } else {
    const _Some = end;
    const _e = _Some;
    if (_e <= 0) {
      hi = 0;
    } else {
      if (_e >= len) {
        hi = len;
      } else {
        let _tmp$2;
        const _p$2 = str.charCodeAt(base + _e | 0);
        if (_p$2 >= 56320 && _p$2 <= 57343) {
          const _p$3 = str.charCodeAt((base + _e | 0) - 1 | 0);
          _tmp$2 = _p$3 >= 55296 && _p$3 <= 56319;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          hi = _e - 1 | 0;
        } else {
          hi = _e;
        }
      }
    }
  }
  return lo >= hi ? new _M0TPC16string10StringView(str, base + lo | 0, base + lo | 0) : new _M0TPC16string10StringView(str, base + lo | 0, base + hi | 0);
}
function _M0MPC16string10StringView18escape__to_2einnerN14flush__segmentS356(_env, seg, i) {
  const logger = _env._1;
  const self = _env._0;
  if (i > seg) {
    logger.method_table.method_2(logger.self, _M0MPC16string10StringView21clamped__view_2einner(self, seg, i));
    return;
  } else {
    return;
  }
}
function _M0MPC16string10StringView18escape__to_2einner(self, logger, quote) {
  if (quote) {
    logger.method_table.method_3(logger.self, 34);
  }
  const len = self.end - self.start | 0;
  const _env = { _0: self, _1: logger };
  let _tmp$2 = 0;
  let _tmp$3 = 0;
  _L: while (true) {
    const i = _tmp$2;
    const seg = _tmp$3;
    if (i >= len) {
      _M0MPC16string10StringView18escape__to_2einnerN14flush__segmentS356(_env, seg, i);
      break;
    }
    const code = self.str.charCodeAt(self.start + i | 0);
    let c;
    _L$2: {
      switch (code) {
        case 34: {
          c = code;
          break _L$2;
        }
        case 92: {
          c = code;
          break _L$2;
        }
        case 10: {
          _M0MPC16string10StringView18escape__to_2einnerN14flush__segmentS356(_env, seg, i);
          logger.method_table.method_0(logger.self, "\\n");
          _tmp$2 = i + 1 | 0;
          _tmp$3 = i + 1 | 0;
          continue _L;
        }
        case 13: {
          _M0MPC16string10StringView18escape__to_2einnerN14flush__segmentS356(_env, seg, i);
          logger.method_table.method_0(logger.self, "\\r");
          _tmp$2 = i + 1 | 0;
          _tmp$3 = i + 1 | 0;
          continue _L;
        }
        case 8: {
          _M0MPC16string10StringView18escape__to_2einnerN14flush__segmentS356(_env, seg, i);
          logger.method_table.method_0(logger.self, "\\b");
          _tmp$2 = i + 1 | 0;
          _tmp$3 = i + 1 | 0;
          continue _L;
        }
        case 9: {
          _M0MPC16string10StringView18escape__to_2einnerN14flush__segmentS356(_env, seg, i);
          logger.method_table.method_0(logger.self, "\\t");
          _tmp$2 = i + 1 | 0;
          _tmp$3 = i + 1 | 0;
          continue _L;
        }
        default: {
          if (code < 32) {
            _M0MPC16string10StringView18escape__to_2einnerN14flush__segmentS356(_env, seg, i);
            logger.method_table.method_0(logger.self, "\\u{");
            logger.method_table.method_4(logger.self, { self: _M0MPC14byte4Byte7to__hex(code & 255), method_table: _M0FP052String_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
            logger.method_table.method_0(logger.self, "}");
            _tmp$2 = i + 1 | 0;
            _tmp$3 = i + 1 | 0;
            continue _L;
          } else {
            _tmp$2 = i + 1 | 0;
            continue _L;
          }
        }
      }
    }
    _M0MPC16string10StringView18escape__to_2einnerN14flush__segmentS356(_env, seg, i);
    logger.method_table.method_3(logger.self, 92);
    logger.method_table.method_3(logger.self, c);
    _tmp$2 = i + 1 | 0;
    _tmp$3 = i + 1 | 0;
    continue;
  }
  if (quote) {
    logger.method_table.method_3(logger.self, 34);
    return;
  } else {
    return;
  }
}
function _M0MPC16string6String14escape_2einner(self, quote) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPC16string10StringView18escape__to_2einner(new _M0TPC16string10StringView(self, 0, self.length), { self: buf, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger }, quote);
  return buf.val;
}
function _M0IP016_24default__implPB2Eq10not__equalGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(x, y) {
  return !_M0IP215Sam_2dHui_2ddot9moon_2dzk2FrPB2Eq5equal(x, y);
}
function _M0IP016_24default__implPB2Eq10not__equalGRPC16string10StringViewE(x, y) {
  return !_M0IPC16string10StringViewPB2Eq5equal(x, y);
}
function _M0FPB14avalanche__acc(acc) {
  let acc$2 = acc;
  acc$2 = acc$2 ^ (acc$2 >>> 15 | 0);
  acc$2 = Math.imul(acc$2, -2048144777) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 13 | 0);
  acc$2 = Math.imul(acc$2, -1028477379) | 0;
  acc$2 = acc$2 ^ (acc$2 >>> 16 | 0);
  return acc$2;
}
function _M0FPB13finalize__acc(acc) {
  return _M0FPB14avalanche__acc(acc);
}
function _M0IP016_24default__implPB6Logger28write__string__interpolationGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0IP016_24default__implPB6Logger5writeGRPB13StringBuilderE(self, show) {
  show.method_table.method_0(show.self, { self: self, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
}
function _M0MPC16string6String21clamped__view_2einner(self, start, end) {
  const len = self.length;
  let lo;
  if (start <= 0) {
    lo = 0;
  } else {
    if (start >= len) {
      lo = len;
    } else {
      let _tmp$2;
      const _p$2 = self.charCodeAt(start);
      if (_p$2 >= 56320 && _p$2 <= 57343) {
        const _p$3 = self.charCodeAt(start - 1 | 0);
        _tmp$2 = _p$3 >= 55296 && _p$3 <= 56319;
      } else {
        _tmp$2 = false;
      }
      if (_tmp$2) {
        lo = start + 1 | 0;
      } else {
        lo = start;
      }
    }
  }
  let hi;
  if (end === undefined) {
    hi = len;
  } else {
    const _Some = end;
    const _e = _Some;
    if (_e <= 0) {
      hi = 0;
    } else {
      if (_e >= len) {
        hi = len;
      } else {
        let _tmp$2;
        const _p$2 = self.charCodeAt(_e);
        if (_p$2 >= 56320 && _p$2 <= 57343) {
          const _p$3 = self.charCodeAt(_e - 1 | 0);
          _tmp$2 = _p$3 >= 55296 && _p$3 <= 56319;
        } else {
          _tmp$2 = false;
        }
        if (_tmp$2) {
          hi = _e - 1 | 0;
        } else {
          hi = _e;
        }
      }
    }
  }
  return lo >= hi ? new _M0TPC16string10StringView(self, lo, lo) : new _M0TPC16string10StringView(self, lo, hi);
}
function _M0IP016_24default__implPB6Logger16write__substringGRPB13StringBuilderE(self, value, start, len) {
  _M0IPB13StringBuilderPB6Logger11write__view(self, _M0MPC16string6String21clamped__view_2einner(value, start, start + len | 0));
}
function _M0IP016_24default__implPB4Show6outputGiE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC13int3IntPB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGsE(self, logger) {
  logger.method_table.method_0(logger.self, self);
}
function _M0IP016_24default__implPB4Show6outputGdE(self, logger) {
  logger.method_table.method_0(logger.self, _M0IPC16double6DoublePB4Show10to__string(self));
}
function _M0IP016_24default__implPB4Show6outputGbE(self, logger) {
  logger.method_table.method_0(logger.self, self ? "true" : "false");
}
function _M0IP016_24default__implPB4Show10to__stringGRPC14json10ParseErrorE(self) {
  const logger = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPC14json10ParseErrorPB4Show6output(self, { self: logger, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
  return logger.val;
}
function _M0IP016_24default__implPB4Show10to__stringGRPB7FailureE(self) {
  const logger = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0IPB7FailurePB4Show6output(self, { self: logger, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger });
  return logger.val;
}
function _M0MPB4Iter4nextGUsRPC14json4JsonEE(self) {
  const _func = self.f;
  const result = _func();
  const _bind = self.size_hint;
  if (result === undefined) {
    self.size_hint = _M0MPB4Iter4nextN6constrS418GUsRPC14json4JsonEE;
  } else {
    if (_bind === undefined) {
    } else {
      const _Some = _bind;
      const _n = _Some;
      self.size_hint = _n > 0 ? _n - 1 | 0 : _M0MPB4Iter4nextN6constrS417GUsRPC14json4JsonEE;
    }
  }
  return result;
}
function _M0MPC13int3Int18to__string_2einner(self, radix) {
  return _M0FPB19int__to__string__js(self, radix);
}
function _M0MPC15int645Int6418to__string_2einner(self, radix) {
  return _M0FPB21int64__to__string__js(self, radix);
}
function _M0MPB4Iter4IterGUsRPC14json4JsonEE(f, size_hint) {
  let size_hint$2;
  if (size_hint === undefined) {
    size_hint$2 = undefined;
  } else {
    const _Some = size_hint;
    const _n = _Some;
    size_hint$2 = _n > 0 ? _n : _M0MPB4Iter4IterN6constrS429GUsRPC14json4JsonEE;
  }
  return new _M0TPB4IterGUsRPC14json4JsonEE(f, size_hint$2);
}
function _M0MPC16string10StringView11code__units(self) {
  const _p$2 = self.str.length;
  let _bind;
  if (_p$2 <= 0) {
    _bind = [];
  } else {
    const _p$3 = $make_array_len_and_init(_p$2, self.str.charCodeAt(0));
    let _tmp$2 = 1;
    while (true) {
      const _p$4 = _tmp$2;
      if (_p$4 < _p$2) {
        if (_p$4 >>> 0 < _p$3.length) {
          _p$3[_p$4] = self.str.charCodeAt(_p$4);
        } else {
          $oob();
        }
        _tmp$2 = _p$4 + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    _bind = _p$3;
  }
  const _bind$2 = self.start;
  const _bind$3 = self.end;
  const _bind$4 = _bind.length;
  const _bind$5 = _bind$2 < 0 ? 0 : _bind$2 > _bind$4 ? _bind$4 : _bind$2;
  const _bind$6 = _bind$3 < 0 ? 0 : _bind$3 > _bind$4 ? _bind$4 : _bind$3;
  return new _M0TPB9ArrayViewGkE(_bind, _bind$5, _bind$6 > _bind$5 ? _bind$6 : _bind$5);
}
function _M0MPC16string10StringView9to__owned(self) {
  return self.str.substring(self.start, self.end);
}
function _M0MPC16string6String20unsafe__range__equal(self, start, other, other_start, len) {
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < len) {
      if (self.charCodeAt(start + i | 0) === other.charCodeAt(other_start + i | 0)) {
      } else {
        return false;
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return true;
}
function _M0IPC16string10StringViewPB2Eq5equal(self, other) {
  const len = self.end - self.start | 0;
  if (len === (other.end - other.start | 0)) {
    if (self.str === other.str && self.start === other.start) {
      return true;
    }
    return _M0MPC16string6String20unsafe__range__equal(self.str, self.start, other.str, other.start, len);
  } else {
    return false;
  }
}
function _M0MPC16string6String19exact__view_2einner(self, start, end) {
  const len = self.length;
  let end$2;
  if (end === undefined) {
    end$2 = len;
  } else {
    const _Some = end;
    const _end = _Some;
    end$2 = _end;
  }
  if (start >= 0 && (start <= end$2 && end$2 <= len)) {
    if (start < len) {
      const _p$2 = self.charCodeAt(start);
      if (!(_p$2 >= 56320 && _p$2 <= 57343)) {
      } else {
        $panic();
      }
    }
    if (end$2 < len) {
      const _p$2 = self.charCodeAt(end$2);
      if (!(_p$2 >= 56320 && _p$2 <= 57343)) {
      } else {
        $panic();
      }
    }
    return new _M0TPC16string10StringView(self, start, end$2);
  } else {
    return $panic();
  }
}
function _M0MPC16string6String24char__length__ge_2einner(self, len, start, end) {
  let end$2;
  if (end === undefined) {
    end$2 = self.length;
  } else {
    const _Some = end;
    end$2 = _Some;
  }
  let _tmp$2 = start;
  let _tmp$3 = 0;
  while (true) {
    const index = _tmp$2;
    const count = _tmp$3;
    if (index < end$2 && count < len) {
      const c1 = self.charCodeAt(index);
      if (c1 >= 55296 && c1 <= 56319 && (index + 1 | 0) < end$2) {
        const c2 = self.charCodeAt(index + 1 | 0);
        if (c2 >= 56320 && c2 <= 57343) {
          _tmp$2 = index + 2 | 0;
          _tmp$3 = count + 1 | 0;
          continue;
        } else {
          $panic("invalid surrogate pair");
        }
      }
      _tmp$2 = index + 1 | 0;
      _tmp$3 = count + 1 | 0;
      continue;
    } else {
      return count >= len;
    }
  }
}
function _M0MPC16string6String31offset__of__nth__char__backward(self, n, start_offset, end_offset) {
  let _tmp$2 = end_offset;
  let _tmp$3 = 0;
  while (true) {
    const utf16_offset = _tmp$2;
    const char_count = _tmp$3;
    if ((utf16_offset - 1 | 0) >= start_offset && char_count < n) {
      const c = self.charCodeAt(utf16_offset - 1 | 0);
      if (c >= 56320 && c <= 57343) {
        _tmp$2 = utf16_offset - 2 | 0;
        _tmp$3 = char_count + 1 | 0;
        continue;
      } else {
        _tmp$2 = utf16_offset - 1 | 0;
        _tmp$3 = char_count + 1 | 0;
        continue;
      }
    } else {
      return char_count < n || utf16_offset < start_offset ? undefined : utf16_offset;
    }
  }
}
function _M0MPC16string6String30offset__of__nth__char__forward(self, n, start_offset, end_offset) {
  if (start_offset >= 0 && start_offset <= end_offset) {
    let _tmp$2 = start_offset;
    let _tmp$3 = 0;
    while (true) {
      const utf16_offset = _tmp$2;
      const char_count = _tmp$3;
      if (utf16_offset < end_offset && char_count < n) {
        const c = self.charCodeAt(utf16_offset);
        if (c >= 55296 && c <= 56319) {
          _tmp$2 = utf16_offset + 2 | 0;
          _tmp$3 = char_count + 1 | 0;
          continue;
        } else {
          _tmp$2 = utf16_offset + 1 | 0;
          _tmp$3 = char_count + 1 | 0;
          continue;
        }
      } else {
        return char_count < n || utf16_offset >= end_offset ? undefined : utf16_offset;
      }
    }
  } else {
    return $panic("Invalid start index");
  }
}
function _M0MPC16string6String29offset__of__nth__char_2einner(self, i, start, end) {
  let end$2;
  if (end === undefined) {
    end$2 = self.length;
  } else {
    const _Some = end;
    end$2 = _Some;
  }
  return i >= 0 ? _M0MPC16string6String30offset__of__nth__char__forward(self, i, start, end$2) : _M0MPC16string6String31offset__of__nth__char__backward(self, -i | 0, start, end$2);
}
function _M0IPB13StringBuilderPB6Logger11write__view(self, str) {
  self.val = `${self.val}${_M0MPC16string10StringView9to__owned(str)}`;
}
function _M0IPC16string6StringPB4Show10to__string(self) {
  return self;
}
function _M0MPC16string6String6repeat(self, n) {
  if (n < 0) {
    return $panic("negative repeat count");
  } else {
    if (n === 0) {
      return "";
    } else {
      if (n === 1) {
        return self;
      } else {
        const len = self.length;
        const total = Math.imul(len, n) | 0;
        if (len === 0 || (total / n | 0) === len) {
          const buf = _M0MPB13StringBuilder21StringBuilder_2einner(total);
          const str = self;
          let _tmp$2 = 0;
          while (true) {
            const _ = _tmp$2;
            if (_ < n) {
              buf.val = `${buf.val}${str}`;
              _tmp$2 = _ + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          return buf.val;
        } else {
          return $panic("repeat result too large");
        }
      }
    }
  }
}
function _M0MPC16string10StringView11has__prefix(self, str) {
  const str_len = str.end - str.start | 0;
  return str_len <= (self.end - self.start | 0) ? (str_len === 0 || self.str.charCodeAt(self.start) === str.str.charCodeAt(str.start) ? _M0MPC16string6String20unsafe__range__equal(self.str, self.start, str.str, str.start, str_len) : false) : false;
}
function _M0FPB23array__growth__capacity(current, len, required) {
  if (required < len) {
    $panic("Array capacity overflow");
  }
  const start = current === 0 ? 8 : current;
  let _tmp$2 = start;
  while (true) {
    const space = _tmp$2;
    if (space < required) {
      const next = Math.imul(space, 2) | 0;
      if (next <= space) {
        return required;
      }
      _tmp$2 = next;
      continue;
    } else {
      return space;
    }
  }
}
function _M0MPC15array5Array8capacityGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array8capacityGcE(self) {
  return self.buf.length;
}
function _M0MPC15array5Array14resize__bufferGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array14resize__bufferGcE(self, new_capacity) {
  const old_buf = self.buf;
  self.buf = [];
  const len = self.len;
  const copy_len = len < new_capacity ? len : new_capacity;
  const new_buf = _M0MPB18UninitializedArray23make__and__blit_2einnerGcE(old_buf, new_capacity, copy_len, 0, 0);
  self.buf = new_buf;
}
function _M0MPC15array5Array7reallocGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self, new_cap);
}
function _M0MPC15array5Array7reallocGcE(self, required) {
  const old_cap = _M0MPC15array5Array8capacityGcE(self);
  const new_cap = _M0FPB23array__growth__capacity(old_cap, self.len, required);
  _M0MPC15array5Array14resize__bufferGcE(self, new_cap);
}
function _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0MPC15array5Array4pushGcE(self, value) {
  if (self.len === self.buf.length) {
    _M0MPC15array5Array7reallocGcE(self, self.len + 1 | 0);
  }
  const length = self.len;
  self.buf[length] = value;
  self.len = length + 1 | 0;
}
function _M0FPB36string__contains__code__unit__scalar(str, start, end, code) {
  let _tmp$2 = start;
  while (true) {
    const i = _tmp$2;
    if (i < end) {
      if (str.charCodeAt(i) === code) {
        return true;
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FPB28string__contains__code__unit(str, start, end, code) {
  return _M0FPB36string__contains__code__unit__scalar(str, start, end, code);
}
function _M0MPC16string10StringView20contains__code__unit(self, code) {
  return _M0FPB28string__contains__code__unit(self.str, self.start, self.end, code);
}
function _M0FPB23build__ascii__char__set(chars) {
  let bits0 = 0;
  let bits1 = 0;
  let bits2 = 0;
  let bits3 = 0;
  const _bind = chars.str;
  const _bind$2 = chars.start;
  const _bind$3 = chars.end;
  let _tmp$2 = _bind$2;
  while (true) {
    const _string_index = _tmp$2;
    if (_string_index < _bind$3) {
      let _decoded_next_string_index;
      let _decoded_char;
      _L: {
        const _bind$4 = _bind.charCodeAt(_string_index);
        if (_bind$4 >= 55296 && _bind$4 <= 56319 && (_string_index + 1 | 0) < _bind$3) {
          const _bind$5 = _bind.charCodeAt(_string_index + 1 | 0);
          if (_bind$5 >= 56320 && _bind$5 <= 57343) {
            const _tmp$3 = _string_index + 2 | 0;
            const _p$2 = (((Math.imul(_bind$4 - 55296 | 0, 1024) | 0) + _bind$5 | 0) - 56320 | 0) + 65536 | 0;
            _decoded_next_string_index = _tmp$3;
            _decoded_char = _p$2;
            break _L;
          } else {
            const _tmp$3 = _string_index + 1 | 0;
            const _p$2 = _bind$4;
            _decoded_next_string_index = _tmp$3;
            _decoded_char = _p$2;
            break _L;
          }
        } else {
          const _tmp$3 = _string_index + 1 | 0;
          const _p$2 = _bind$4;
          _decoded_next_string_index = _tmp$3;
          _decoded_char = _p$2;
          break _L;
        }
      }
      const code = _decoded_char;
      if (code >>> 0 < 128 >>> 0) {
        const bit = 1 << (code & 31);
        const _bind$4 = code >>> 5 | 0;
        switch (_bind$4) {
          case 0: {
            bits0 = bits0 | bit;
            break;
          }
          case 1: {
            bits1 = bits1 | bit;
            break;
          }
          case 2: {
            bits2 = bits2 | bit;
            break;
          }
          default: {
            bits3 = bits3 | bit;
          }
        }
      } else {
        return undefined;
      }
      _tmp$2 = _decoded_next_string_index;
      continue;
    } else {
      break;
    }
  }
  return { _0: bits0, _1: bits1, _2: bits2, _3: bits3 };
}
function _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, code) {
  if (code >>> 0 < 128 >>> 0) {
    const bit = 1 << (code & 31);
    const _bind = code >>> 5 | 0;
    switch (_bind) {
      case 0: {
        return (bits0 & bit) !== 0;
      }
      case 1: {
        return (bits1 & bit) !== 0;
      }
      case 2: {
        return (bits2 & bit) !== 0;
      }
      default: {
        return (bits3 & bit) !== 0;
      }
    }
  } else {
    return false;
  }
}
function _M0FPB34string__trim__start__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp$2 = start;
  while (true) {
    const pos = _tmp$2;
    let _tmp$3;
    if (pos < end) {
      const _p$2 = str.charCodeAt(pos);
      _tmp$3 = _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, _p$2);
    } else {
      _tmp$3 = false;
    }
    if (_tmp$3) {
      _tmp$2 = pos + 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function _M0FPB32string__trim__end__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3) {
  let _tmp$2 = end;
  while (true) {
    const pos = _tmp$2;
    let _tmp$3;
    if (pos > start) {
      const _p$2 = str.charCodeAt(pos - 1 | 0);
      _tmp$3 = _M0FPB26ascii__char__set__contains(bits0, bits1, bits2, bits3, _p$2);
    } else {
      _tmp$3 = false;
    }
    if (_tmp$3) {
      _tmp$2 = pos - 1 | 0;
      continue;
    } else {
      return pos;
    }
  }
}
function _M0FPB26string__trim__start__ascii(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return _M0FPB34string__trim__start__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3);
}
function _M0FPB24string__trim__end__ascii(str, start, end, _chars, bits0, bits1, bits2, bits3) {
  return _M0FPB32string__trim__end__ascii__scalar(str, start, end, bits0, bits1, bits2, bits3);
}
function _M0MPC16string10StringView14contains__char(self, c) {
  const len = self.end - self.start | 0;
  if (len > 0) {
    const c$2 = c;
    if (c$2 >= 0 && c$2 <= 65535) {
      return _M0MPC16string10StringView20contains__code__unit(self, c$2 & 65535);
    } else {
      if (c$2 < 0) {
        return false;
      } else {
        if (len >= 2) {
          const adj = c$2 - 65536 | 0;
          const high = 55296 + (adj >> 10) | 0;
          if (high <= 65535) {
            const high$2 = high & 65535;
            const low = (56320 + (adj & 1023) | 0) & 65535;
            let _tmp$2 = 0;
            while (true) {
              const i = _tmp$2;
              if (i < (len - 1 | 0)) {
                if (self.str.charCodeAt(self.start + i | 0) === high$2) {
                  if (self.str.charCodeAt(self.start + (i + 1 | 0) | 0) === low) {
                    return true;
                  }
                  _tmp$2 = i + 2 | 0;
                  continue;
                }
                _tmp$2 = i + 1 | 0;
                continue;
              } else {
                break;
              }
            }
          } else {
            return false;
          }
        } else {
          return false;
        }
      }
    }
    return false;
  } else {
    return false;
  }
}
function _M0MPC16string10StringView24trim__start__with__chars(self, chars) {
  let _tmp$2 = self;
  while (true) {
    const x = _tmp$2;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, 0, x.start, x.end));
      const _tmp$3 = x.str;
      const _bind = _M0MPC16string6String29offset__of__nth__char_2einner(x.str, 1, x.start, x.end);
      let _tmp$4;
      if (_bind === undefined) {
        _tmp$4 = x.end;
      } else {
        const _Some = _bind;
        _tmp$4 = _Some;
      }
      const _x = new _M0TPC16string10StringView(_tmp$3, _tmp$4, x.end);
      if (_M0MPC16string10StringView14contains__char(chars, _c)) {
        _tmp$2 = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function _M0MPC16string10StringView22trim__end__with__chars(self, chars) {
  let _tmp$2 = self;
  while (true) {
    const x = _tmp$2;
    if ((x.end - x.start | 0) === 0) {
      return x;
    } else {
      const _c = _M0MPC16string6String16unsafe__char__at(x.str, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
      const _x = new _M0TPC16string10StringView(x.str, x.start, _M0MPC16string6String29offset__of__nth__char_2einner(x.str, -1, x.start, x.end));
      if (_M0MPC16string10StringView14contains__char(chars, _c)) {
        _tmp$2 = _x;
        continue;
      } else {
        return x;
      }
    }
  }
}
function _M0MPC16string10StringView12trim_2einner(self, chars) {
  const _bind = _M0FPB23build__ascii__char__set(chars);
  if (_bind === undefined) {
    return _M0MPC16string10StringView22trim__end__with__chars(_M0MPC16string10StringView24trim__start__with__chars(self, chars), chars);
  } else {
    const _Some = _bind;
    const _x = _Some;
    const _bits0 = _x._0;
    const _bits1 = _x._1;
    const _bits2 = _x._2;
    const _bits3 = _x._3;
    const start = _M0FPB26string__trim__start__ascii(self.str, self.start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    const end = _M0FPB24string__trim__end__ascii(self.str, start, self.end, chars, _bits0, _bits1, _bits2, _bits3);
    return new _M0TPC16string10StringView(self.str, start, end);
  }
}
function _M0MPC16string6String12trim_2einner(self, chars) {
  return _M0MPC16string10StringView12trim_2einner(new _M0TPC16string10StringView(self, 0, self.length), chars);
}
function _M0MPC16string6String4trim(self, chars$46$opt) {
  let chars;
  if (chars$46$opt === undefined) {
    chars = _M0MPC16string6String4trimN6recordS796;
  } else {
    const _Some = chars$46$opt;
    chars = _Some;
  }
  return _M0MPC16string6String12trim_2einner(self, chars);
}
function _M0MPC16string10StringView3get(self, idx) {
  return idx >= 0 && idx < (self.end - self.start | 0) ? self.str.charCodeAt(self.start + idx | 0) : -1;
}
function _M0MPC16string10StringView9get__char(self, idx) {
  if (idx >= 0 && idx < (self.end - self.start | 0)) {
    const c = self.str.charCodeAt(self.start + idx | 0);
    if (c >= 55296 && c <= 56319) {
      if ((idx + 1 | 0) < (self.end - self.start | 0)) {
        const next = self.str.charCodeAt(self.start + (idx + 1 | 0) | 0);
        return next >= 56320 && next <= 57343 ? _M0FPB32code__point__of__surrogate__pair(c, next) : -1;
      } else {
        return -1;
      }
    } else {
      return c >= 56320 && c <= 57343 ? -1 : c;
    }
  } else {
    return -1;
  }
}
function _M0IPC16string6StringPB12ToStringView16to__string__view(self) {
  return new _M0TPC16string10StringView(self, 0, self.length);
}
function _M0FPB19join__string__viewsGsE(parts, separator) {
  if ((parts.end - parts.start | 0) === 0) {
    return "";
  } else {
    if ((parts.end - parts.start | 0) === 1) {
      const _one = parts.buf[parts.start];
      return _M0MPC16string10StringView9to__owned(_M0IPC16string6StringPB12ToStringView16to__string__view(_one));
    } else {
      const _first = parts.buf[parts.start];
      const _x_buf = parts.buf;
      const _x_start = 1 + parts.start | 0;
      const _x_end = parts.end;
      const separator$2 = _M0MPC16string10StringView9to__owned(separator);
      let result = _M0MPC16string10StringView9to__owned(_M0IPC16string6StringPB12ToStringView16to__string__view(_first));
      const _bind = _x_end - _x_start | 0;
      let _tmp$2 = 0;
      while (true) {
        const _ = _tmp$2;
        if (_ < _bind) {
          const part = _x_buf[_x_start + _ | 0];
          result = `${result}${separator$2}`;
          result = `${result}${_M0MPC16string10StringView9to__owned(_M0IPC16string6StringPB12ToStringView16to__string__view(part))}`;
          _tmp$2 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return result;
    }
  }
}
function _M0IPC13int3IntPB4Show10to__string(self) {
  return _M0MPC13int3Int18to__string_2einner(self, 10);
}
function _M0MPC15array5Array20unsafe__make__uninitGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(len) {
  return new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(new Array(len), len);
}
function _M0MPC15array9ArrayView4joinGsE(self, separator) {
  return _M0FPB19join__string__viewsGsE(self, separator);
}
function _M0MPC16option6Option10unwrap__orGcE(self, default$$) {
  if (self === -1) {
    return default$$;
  } else {
    const _Some = self;
    const _t = _Some;
    return _t;
  }
}
function _M0MPC16option6Option3mapGRPC16string10StringViewsE(self, f) {
  if (self === undefined) {
    return undefined;
  } else {
    const _Some = self;
    const _t = _Some;
    return f(_t);
  }
}
function _M0FPB21calc__grow__threshold(capacity) {
  return (Math.imul(capacity / 16 | 0, 13) | 0) + ((Math.imul(capacity % 16 | 0, 13) | 0) / 16 | 0) | 0;
}
function _M0MPC13int3Int20next__power__of__two(self) {
  if (self >= 0) {
    if (self <= 1) {
      return 1;
    }
    if (self > 1073741824) {
      return 1073741824;
    }
    return (2147483647 >> (Math.clz32(self - 1 | 0) - 1 | 0)) + 1 | 0;
  } else {
    return $panic();
  }
}
function _M0FPB8new__mapGssE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGssE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB8new__mapGibE(capacity) {
  const capacity$2 = _M0MPC13int3Int20next__power__of__two(capacity);
  const _bind = capacity$2 - 1 | 0;
  const _bind$2 = _M0FPB21calc__grow__threshold(capacity$2);
  const _bind$3 = $make_array_len_and_init(capacity$2, undefined);
  const _bind$4 = undefined;
  return new _M0TPB3MapGibE(_bind$3, 0, capacity$2, _bind, _bind$2, _bind$4, -1);
}
function _M0FPB21capacity__for__length(length) {
  if (length <= _M0FPB21calc__grow__threshold(1073741824)) {
    let capacity = _M0MPC13int3Int20next__power__of__two(length);
    if (length > _M0FPB21calc__grow__threshold(capacity)) {
      capacity = Math.imul(capacity, 2) | 0;
    }
    return capacity;
  } else {
    return $panic("Map capacity overflow");
  }
}
function _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp$2 = self.entries;
    const _p$2 = _bind >>> 0 < _tmp$2.length ? _tmp$2[_bind] : $oob();
    let _tmp$3;
    if (_p$2 === undefined) {
      _tmp$3 = $panic();
    } else {
      const _p$3 = _p$2;
      _tmp$3 = _p$3;
    }
    _tmp$3.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map20add__entry__to__tailGibE(self, idx, entry) {
  const _bind = self.tail;
  if (_bind === -1) {
    self.head = entry;
  } else {
    const _tmp$2 = self.entries;
    const _p$2 = _bind >>> 0 < _tmp$2.length ? _tmp$2[_bind] : $oob();
    let _tmp$3;
    if (_p$2 === undefined) {
      _tmp$3 = $panic();
    } else {
      const _p$3 = _p$2;
      _tmp$3 = _p$3;
    }
    _tmp$3.next = entry;
  }
  self.tail = idx;
  self.entries[idx] = entry;
  self.size = self.size + 1 | 0;
}
function _M0MPB3Map10set__entryGsRPC14json4JsonE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10set__entryGibE(self, entry, new_idx) {
  const _bind = entry.next;
  if (_bind === undefined) {
    self.tail = new_idx;
  } else {
    const _Some = _bind;
    const _next = _Some;
    _next.prev = new_idx;
  }
  self.entries[new_idx] = entry;
}
function _M0MPB3Map10push__awayGsRPC14json4JsonE(self, idx, entry) {
  let _tmp$2 = entry.psl + 1 | 0;
  let _tmp$3 = idx + 1 & self.capacity_mask;
  let _tmp$4 = entry;
  while (true) {
    const psl = _tmp$2;
    const idx$2 = _tmp$3;
    const entry$2 = _tmp$4;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGsRPC14json4JsonE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGsRPC14json4JsonE(self, entry$2, idx$2);
        _tmp$2 = _curr_entry.psl + 1 | 0;
        _tmp$3 = idx$2 + 1 & self.capacity_mask;
        _tmp$4 = _curr_entry;
        continue;
      } else {
        _tmp$2 = psl + 1 | 0;
        _tmp$3 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map10push__awayGibE(self, idx, entry) {
  let _tmp$2 = entry.psl + 1 | 0;
  let _tmp$3 = idx + 1 & self.capacity_mask;
  let _tmp$4 = entry;
  while (true) {
    const psl = _tmp$2;
    const idx$2 = _tmp$3;
    const entry$2 = _tmp$4;
    const _bind = self.entries[idx$2];
    if (_bind === undefined) {
      entry$2.psl = psl;
      _M0MPB3Map10set__entryGibE(self, entry$2, idx$2);
      return;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (psl > _curr_entry.psl) {
        entry$2.psl = psl;
        _M0MPB3Map10set__entryGibE(self, entry$2, idx$2);
        _tmp$2 = _curr_entry.psl + 1 | 0;
        _tmp$3 = idx$2 + 1 & self.capacity_mask;
        _tmp$4 = _curr_entry;
        continue;
      } else {
        _tmp$2 = psl + 1 | 0;
        _tmp$3 = idx$2 + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGsRPC14json4JsonE(self, outer) {
  const hash = outer.hash;
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp$2;
    const idx = _tmp$3;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGsRPC14json4JsonE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, outer);
        return undefined;
      } else {
        _tmp$2 = psl + 1 | 0;
        _tmp$3 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map20rehash__place__entryGibE(self, outer) {
  const hash = outer.hash;
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp$2;
    const idx = _tmp$3;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      outer.psl = psl;
      outer.prev = self.tail;
      _M0MPB3Map20add__entry__to__tailGibE(self, idx, outer);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr = _Some;
      if (psl > _curr.psl) {
        _M0MPB3Map10push__awayGibE(self, idx, _curr);
        outer.psl = psl;
        outer.prev = self.tail;
        _M0MPB3Map20add__entry__to__tailGibE(self, idx, outer);
        return undefined;
      } else {
        _tmp$2 = psl + 1 | 0;
        _tmp$3 = idx + 1 & self.capacity_mask;
        continue;
      }
    }
  }
}
function _M0MPB3Map4growGsRPC14json4JsonE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp$2 = old_head;
  while (true) {
    const x = _tmp$2;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGsRPC14json4JsonE(self, _e);
      _tmp$2 = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map4growGibE(self) {
  const old_head = self.head;
  const new_capacity = self.capacity << 1;
  self.entries = $make_array_len_and_init(new_capacity, undefined);
  self.capacity = new_capacity;
  self.capacity_mask = new_capacity - 1 | 0;
  self.grow_at = _M0FPB21calc__grow__threshold(self.capacity);
  self.size = 0;
  self.head = undefined;
  self.tail = -1;
  let _tmp$2 = old_head;
  while (true) {
    const x = _tmp$2;
    if (x === undefined) {
      return;
    } else {
      const _Some = x;
      const _e = _Some;
      const next_in_chain = _e.next;
      _e.next = undefined;
      _M0MPB3Map20rehash__place__entryGibE(self, _e);
      _tmp$2 = next_in_chain;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGsRPC14json4JsonE(self, key, value, hash) {
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp$2;
    const idx = _tmp$3;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsRPC14json4JsonE(self);
        _tmp$2 = 0;
        _tmp$3 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGsRPC14json4JsonE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsRPC14json4JsonE(self);
          _tmp$2 = 0;
          _tmp$3 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsRPC14json4JsonE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGsRPC14json4JsonE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry);
        return undefined;
      }
      _tmp$2 = psl + 1 | 0;
      _tmp$3 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGssE(self, key, value, hash) {
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp$2;
    const idx = _tmp$3;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGsRPC14json4JsonE(self);
        _tmp$2 = 0;
        _tmp$3 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGsRPC14json4JsonE(self);
          _tmp$2 = 0;
          _tmp$3 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGsRPC14json4JsonE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGssE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGsRPC14json4JsonE(self, idx, entry);
        return undefined;
      }
      _tmp$2 = psl + 1 | 0;
      _tmp$3 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map15set__with__hashGibE(self, key, value, hash) {
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const psl = _tmp$2;
    const idx = _tmp$3;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      if (self.size >= self.grow_at) {
        _M0MPB3Map4growGibE(self);
        _tmp$2 = 0;
        _tmp$3 = hash & self.capacity_mask;
        continue;
      }
      const _bind$2 = self.tail;
      const _bind$3 = undefined;
      const entry = new _M0TPB5EntryGibE(_bind$2, _bind$3, psl, hash, key, value);
      _M0MPB3Map20add__entry__to__tailGibE(self, idx, entry);
      return undefined;
    } else {
      const _Some = _bind;
      const _curr_entry = _Some;
      if (_curr_entry.hash === hash && _curr_entry.key === key) {
        _curr_entry.value = value;
        return undefined;
      }
      if (psl > _curr_entry.psl) {
        if (self.size >= self.grow_at) {
          _M0MPB3Map4growGibE(self);
          _tmp$2 = 0;
          _tmp$3 = hash & self.capacity_mask;
          continue;
        }
        _M0MPB3Map10push__awayGibE(self, idx, _curr_entry);
        const _bind$2 = self.tail;
        const _bind$3 = undefined;
        const entry = new _M0TPB5EntryGibE(_bind$2, _bind$3, psl, hash, key, value);
        _M0MPB3Map20add__entry__to__tailGibE(self, idx, entry);
        return undefined;
      }
      _tmp$2 = psl + 1 | 0;
      _tmp$3 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3setGsRPC14json4JsonE(self, key, value) {
  _M0MPB3Map15set__with__hashGsRPC14json4JsonE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGssE(self, key, value) {
  _M0MPB3Map15set__with__hashGssE(self, key, value, _M0IPC16string6StringPB4Hash4hash(key));
}
function _M0MPB3Map3setGibE(self, key, value) {
  _M0MPB3Map15set__with__hashGibE(self, key, value, _M0IPC13int3IntPB4Hash4hash(key));
}
function _M0MPB3Map3MapGssE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGssE(m, e._0, e._1);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGsRPC14json4JsonE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGssE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGsRPC14json4JsonE(m, e._0, e._1);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3MapGibE(arr, capacity) {
  const length = arr.end - arr.start | 0;
  let capacity$2;
  if (capacity === undefined) {
    capacity$2 = length === 0 ? 8 : _M0FPB21capacity__for__length(length);
  } else {
    const _Some = capacity;
    const _capacity = _Some;
    capacity$2 = _capacity >= 0 ? _M0FPB21capacity__for__length(_capacity > length ? _capacity : length) : $panic("capacity must be non-negative");
  }
  const m = _M0FPB8new__mapGibE(capacity$2);
  const _bind = arr.end - arr.start | 0;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind) {
      const e = arr.buf[arr.start + _ | 0];
      _M0MPB3Map3setGibE(m, e._0, e._1);
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return m;
}
function _M0MPB3Map3getGsRPC14json4JsonE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp$2;
    const idx = _tmp$3;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp$2 = i + 1 | 0;
      _tmp$3 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map3getGssE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp$2;
    const idx = _tmp$3;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return undefined;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return _entry.value;
      }
      if (i > _entry.psl) {
        return undefined;
      }
      _tmp$2 = i + 1 | 0;
      _tmp$3 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map8containsGsRPC14json4JsonE(self, key) {
  const hash = _M0IPC16string6StringPB4Hash4hash(key);
  let _tmp$2 = 0;
  let _tmp$3 = hash & self.capacity_mask;
  while (true) {
    const i = _tmp$2;
    const idx = _tmp$3;
    const _bind = self.entries[idx];
    if (_bind === undefined) {
      return false;
    } else {
      const _Some = _bind;
      const _entry = _Some;
      if (_entry.hash === hash && _entry.key === key) {
        return true;
      }
      if (i > _entry.psl) {
        return false;
      }
      _tmp$2 = i + 1 | 0;
      _tmp$3 = idx + 1 & self.capacity_mask;
      continue;
    }
  }
}
function _M0MPB3Map4iterGsRPC14json4JsonE(self) {
  const curr_entry = new _M0TPB8MutLocalGORPB5EntryGsRPC14json4JsonEE(self.head);
  const len = self.size;
  const remaining = new _M0TPB8MutLocalGiE(len);
  return _M0MPB4Iter4IterGUsRPC14json4JsonEE(() => {
    _L: {
      if (remaining.val > 0) {
        const _bind = curr_entry.val;
        if (_bind === undefined) {
          break _L;
        } else {
          const _Some = _bind;
          const _x = _Some;
          const _key = _x.key;
          const _value = _x.value;
          const _next = _x.next;
          curr_entry.val = _next;
          remaining.val = remaining.val - 1 | 0;
          return { _0: _key, _1: _value };
        }
      } else {
        break _L;
      }
    }
    return undefined;
  }, len);
}
function _M0IPC16string6StringPB4Hash4hash(self) {
  let acc = (_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0;
  const _bind = self.length;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < _bind) {
      acc = (acc >>> 0) + (4 >>> 0) | 0;
      const v = self.charCodeAt(i);
      acc = _M0FPB13consume4__acc(acc, v);
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FPB13finalize__acc(acc);
}
function _M0IPC13int3IntPB4Hash4hash(self) {
  const acc = (((_M0FPB4seed >>> 0) + (374761393 >>> 0) | 0) >>> 0) + (4 >>> 0) | 0;
  return _M0FPB13finalize__acc(_M0FPB13consume4__acc(acc, self));
}
function _M0IPB7FailurePB4Show6output(self, logger) {
  const _Failure = self;
  const _msg = _Failure._0;
  logger.method_table.method_0(logger.self, "Failure: ");
  logger.method_table.method_0(logger.self, _msg);
}
function _M0IPC16double6DoublePB4Show10to__string(self) {
  return String(self);
}
function _M0MPC14char4Char7to__hex(char) {
  const code = char;
  return code >= 0 && code <= 255 ? _M0MPC14byte4Byte7to__hex(code & 255) : code <= 65535 ? `${_M0MPC14byte4Byte7to__hex(code >> 8 & 255)}${_M0MPC14byte4Byte7to__hex(code & 255)}` : `${_M0MPC14byte4Byte7to__hex(code >> 16 & 255)}${_M0MPC14byte4Byte7to__hex(code >> 8 & 255)}${_M0MPC14byte4Byte7to__hex(code & 255)}`;
}
function _M0MPC14char4Char11is__control(self) {
  return self >= 0 && self <= 31 ? true : self >= 127 && self <= 159;
}
function _M0MPC14char4Char13is__printable(self) {
  if (_M0MPC14char4Char11is__control(self)) {
    return false;
  }
  const self$2 = self;
  _L: {
    _L$2: {
      if (self$2 >= 57344 && self$2 <= 63743) {
        break _L$2;
      } else {
        if (self$2 >= 983040 && self$2 <= 1048573) {
          break _L$2;
        } else {
          if (self$2 >= 1048576 && self$2 <= 1114109) {
            break _L$2;
          }
        }
      }
      break _L;
    }
    return false;
  }
  _L$2: {
    _L$3: {
      if (self$2 === 173) {
        break _L$3;
      } else {
        if (self$2 >= 1536 && self$2 <= 1541) {
          break _L$3;
        } else {
          if (self$2 === 1564) {
            break _L$3;
          } else {
            if (self$2 === 1757) {
              break _L$3;
            } else {
              if (self$2 === 1807) {
                break _L$3;
              } else {
                if (self$2 >= 2192 && self$2 <= 2193) {
                  break _L$3;
                } else {
                  if (self$2 === 2274) {
                    break _L$3;
                  } else {
                    if (self$2 === 6158) {
                      break _L$3;
                    } else {
                      if (self$2 >= 8203 && self$2 <= 8207) {
                        break _L$3;
                      } else {
                        if (self$2 >= 8234 && self$2 <= 8238) {
                          break _L$3;
                        } else {
                          if (self$2 >= 8288 && self$2 <= 8292) {
                            break _L$3;
                          } else {
                            if (self$2 >= 8294 && self$2 <= 8303) {
                              break _L$3;
                            } else {
                              if (self$2 === 65279) {
                                break _L$3;
                              } else {
                                if (self$2 >= 65529 && self$2 <= 65531) {
                                  break _L$3;
                                } else {
                                  if (self$2 === 69821) {
                                    break _L$3;
                                  } else {
                                    if (self$2 === 69837) {
                                      break _L$3;
                                    } else {
                                      if (self$2 >= 78896 && self$2 <= 78911) {
                                        break _L$3;
                                      } else {
                                        if (self$2 >= 113824 && self$2 <= 113827) {
                                          break _L$3;
                                        } else {
                                          if (self$2 >= 119155 && self$2 <= 119162) {
                                            break _L$3;
                                          } else {
                                            if (self$2 === 917505) {
                                              break _L$3;
                                            } else {
                                              if (self$2 >= 917536 && self$2 <= 917631) {
                                                break _L$3;
                                              }
                                            }
                                          }
                                        }
                                      }
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
      break _L$2;
    }
    return false;
  }
  if (55296 <= self$2 && self$2 <= 57343) {
    return false;
  }
  if (self$2 === 8232 || self$2 === 8233) {
    return false;
  }
  _L$3: {
    _L$4: {
      if (self$2 >= 64976 && self$2 <= 65007) {
        break _L$4;
      } else {
        if (self$2 >= 65534 && self$2 <= 65535) {
          break _L$4;
        } else {
          if (self$2 >= 131070 && self$2 <= 131071) {
            break _L$4;
          } else {
            if (self$2 >= 196606 && self$2 <= 196607) {
              break _L$4;
            } else {
              if (self$2 >= 262142 && self$2 <= 262143) {
                break _L$4;
              } else {
                if (self$2 >= 327678 && self$2 <= 327679) {
                  break _L$4;
                } else {
                  if (self$2 >= 393214 && self$2 <= 393215) {
                    break _L$4;
                  } else {
                    if (self$2 >= 458750 && self$2 <= 458751) {
                      break _L$4;
                    } else {
                      if (self$2 >= 524286 && self$2 <= 524287) {
                        break _L$4;
                      } else {
                        if (self$2 >= 589822 && self$2 <= 589823) {
                          break _L$4;
                        } else {
                          if (self$2 >= 655358 && self$2 <= 655359) {
                            break _L$4;
                          } else {
                            if (self$2 >= 720894 && self$2 <= 720895) {
                              break _L$4;
                            } else {
                              if (self$2 >= 786430 && self$2 <= 786431) {
                                break _L$4;
                              } else {
                                if (self$2 >= 851966 && self$2 <= 851967) {
                                  break _L$4;
                                } else {
                                  if (self$2 >= 917502 && self$2 <= 917503) {
                                    break _L$4;
                                  } else {
                                    if (self$2 >= 983038 && self$2 <= 983039) {
                                      break _L$4;
                                    } else {
                                      if (self$2 >= 1048574 && self$2 <= 1048575) {
                                        break _L$4;
                                      } else {
                                        if (self$2 >= 1114110 && self$2 <= 1114111) {
                                          break _L$4;
                                        }
                                      }
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
            }
          }
        }
      }
      break _L$3;
    }
    return false;
  }
  return true;
}
function _M0MPC14char4Char18escape__to_2einner(self, logger, quote) {
  if (quote) {
    logger.method_table.method_3(logger.self, 39);
  }
  _L: {
    _L$2: {
      if (self === 39) {
        break _L$2;
      } else {
        if (self === 92) {
          break _L$2;
        } else {
          if (self === 10) {
            logger.method_table.method_0(logger.self, "\\n");
          } else {
            if (self === 13) {
              logger.method_table.method_0(logger.self, "\\r");
            } else {
              if (self === 8) {
                logger.method_table.method_0(logger.self, "\\b");
              } else {
                if (self === 9) {
                  logger.method_table.method_0(logger.self, "\\t");
                } else {
                  if (self >= 32 && self <= 126) {
                    logger.method_table.method_3(logger.self, self);
                  } else {
                    if (!_M0MPC14char4Char13is__printable(self)) {
                      logger.method_table.method_0(logger.self, "\\u{");
                      logger.method_table.method_4(logger.self, { self: _M0MPC14char4Char7to__hex(self), method_table: _M0FP052String_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
                      logger.method_table.method_0(logger.self, "}");
                    } else {
                      logger.method_table.method_3(logger.self, self);
                    }
                  }
                }
              }
            }
          }
        }
      }
      break _L;
    }
    logger.method_table.method_3(logger.self, 92);
    logger.method_table.method_3(logger.self, self);
  }
  if (quote) {
    logger.method_table.method_3(logger.self, 39);
    return;
  } else {
    return;
  }
}
function _M0MPC14char4Char14escape_2einner(self, quote) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPC14char4Char18escape__to_2einner(self, { self: buf, method_table: _M0FP092moonbitlang_2fcore_2fbuiltin_2fStringBuilder_24as_24_40moonbitlang_2fcore_2fbuiltin_2eLogger }, quote);
  return buf.val;
}
function _M0MPC15array5Array12unsafe__blitGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(dst, dst_offset, src, src_offset, len) {
  _M0MPC15array10FixedArray12unsafe__blitGRPB17UnsafeMaybeUninitGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineEE(dst.buf, dst_offset, src.buf, src_offset, len);
}
function _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(len, elem) {
  const arr = _M0MPC15array5Array20unsafe__make__uninitGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(len);
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < len) {
      arr.buf[i] = elem;
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return arr;
}
function _M0MPC15array5Array3popGRPC14json10WriteFrameE(self) {
  const len = self.len;
  if (len === 0) {
    return undefined;
  } else {
    const index = len - 1 | 0;
    const v = self.buf[index];
    self.len = index;
    return v;
  }
}
function _M0MPC15array5Array4copyGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(self) {
  const len = self.len;
  if (len === 0) {
    return new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrE([], 0);
  }
  const arr = _M0MPC15array5Array20unsafe__make__uninitGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(len);
  _M0MPC15array5Array12unsafe__blitGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(arr, 0, self, 0, len);
  return arr;
}
function _M0MPC15array5Array4joinGsE(self, separator) {
  return _M0MPC15array9ArrayView4joinGsE(new _M0TPB9ArrayViewGsE(self.buf, 0, self.len), separator);
}
function _M0FPC28internal7strconv9base__errGUiRPC16string10StringViewbEE() {
  return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv14base__err__str));
}
function _M0FPC28internal7strconv25check__and__consume__base(view, base) {
  if (base === 0) {
    _L: {
      let rest;
      _L$2: {
        let rest$2;
        _L$3: {
          let rest$3;
          _L$4: {
            if ((view.end - view.start | 0) >= 2) {
              const _x = view.str.charCodeAt(view.start);
              if (_x === 48) {
                const _x$2 = view.str.charCodeAt(view.start + 1 | 0);
                switch (_x$2) {
                  case 120: {
                    const _x$3 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest$3 = _x$3;
                    break _L$4;
                  }
                  case 88: {
                    const _x$4 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest$3 = _x$4;
                    break _L$4;
                  }
                  case 111: {
                    const _x$5 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest$2 = _x$5;
                    break _L$3;
                  }
                  case 79: {
                    const _x$6 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest$2 = _x$6;
                    break _L$3;
                  }
                  case 98: {
                    const _x$7 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest = _x$7;
                    break _L$2;
                  }
                  case 66: {
                    const _x$8 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    rest = _x$8;
                    break _L$2;
                  }
                  default: {
                    break _L;
                  }
                }
              } else {
                break _L;
              }
            } else {
              break _L;
            }
          }
          return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 16, _1: rest$3, _2: true });
        }
        return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 8, _1: rest$2, _2: true });
      }
      return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 2, _1: rest, _2: true });
    }
    return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 10, _1: view, _2: false });
  } else {
    _L: {
      let rest;
      _L$2: {
        let rest$2;
        _L$3: {
          let rest$3;
          _L$4: {
            if ((view.end - view.start | 0) >= 2) {
              const _x = view.str.charCodeAt(view.start);
              if (_x === 48) {
                const _x$2 = view.str.charCodeAt(view.start + 1 | 0);
                switch (_x$2) {
                  case 120: {
                    const _x$3 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 16) {
                      rest$3 = _x$3;
                      break _L$4;
                    } else {
                      break _L;
                    }
                  }
                  case 88: {
                    const _x$4 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 16) {
                      rest$3 = _x$4;
                      break _L$4;
                    } else {
                      break _L;
                    }
                  }
                  case 111: {
                    const _x$5 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 8) {
                      rest$2 = _x$5;
                      break _L$3;
                    } else {
                      break _L;
                    }
                  }
                  case 79: {
                    const _x$6 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 8) {
                      rest$2 = _x$6;
                      break _L$3;
                    } else {
                      break _L;
                    }
                  }
                  case 98: {
                    const _x$7 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 2) {
                      rest = _x$7;
                      break _L$2;
                    } else {
                      break _L;
                    }
                  }
                  case 66: {
                    const _x$8 = new _M0TPC16string10StringView(view.str, view.start + 2 | 0, view.end);
                    if (base === 2) {
                      rest = _x$8;
                      break _L$2;
                    } else {
                      break _L;
                    }
                  }
                  default: {
                    break _L;
                  }
                }
              } else {
                break _L;
              }
            } else {
              break _L;
            }
          }
          return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 16, _1: rest$3, _2: true });
        }
        return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 8, _1: rest$2, _2: true });
      }
      return new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: 2, _1: rest, _2: true });
    }
    return base >= 2 && base <= 36 ? new _M0DTPC16result6ResultGUiRPC16string10StringViewbERPC15error5ErrorE2Ok({ _0: base, _1: view, _2: false }) : _M0FPC28internal7strconv9base__errGUiRPC16string10StringViewbEE();
  }
}
function _M0FPC28internal7strconv10range__errGuE() {
  return new _M0DTPC16result6ResultGuRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv15range__err__str));
}
function _M0FPC28internal7strconv11syntax__errGlE() {
  return new _M0DTPC16result6ResultGlRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv16syntax__err__str));
}
function _M0FPC28internal7strconv11syntax__errGiE() {
  return new _M0DTPC16result6ResultGiRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv16syntax__err__str));
}
function _M0FPC28internal7strconv11syntax__errGORPC28internal7strconv6NumberE() {
  return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv16syntax__err__str));
}
function _M0FPC28internal7strconv11syntax__errGdE() {
  return new _M0DTPC16result6ResultGdRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv16syntax__err__str));
}
function _M0FPC28internal7strconv11syntax__errGuE() {
  return new _M0DTPC16result6ResultGuRPB7FailureE3Err(new _M0DTPC15error5Error48moonbitlang_2fcore_2fbuiltin_2eFailure_2eFailure(_M0FPC28internal7strconv16syntax__err__str));
}
function _M0EPC16string10StringViewPC28internal7strconv12fold__digitsGlE(self, init, f) {
  let _tmp$2 = self;
  let _tmp$3 = init;
  let _tmp$4 = 0;
  while (true) {
    const str = _tmp$2;
    const ret = _tmp$3;
    const len = _tmp$4;
    _L: {
      if ((str.end - str.start | 0) >= 1) {
        const _x = str.str.charCodeAt(str.start);
        if (_x >= 48 && _x <= 57) {
          const _x$2 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
          _tmp$2 = _x$2;
          _tmp$3 = f(_x - 48 | 0, ret);
          _tmp$4 = len + 1 | 0;
          continue;
        } else {
          if (_x === 95) {
            const _x$2 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
            _tmp$2 = _x$2;
            continue;
          } else {
            break _L;
          }
        }
      } else {
        break _L;
      }
    }
    return { _0: str, _1: ret, _2: len };
  }
}
function _M0FPC28internal7strconv13parse__digits(s, x) {
  return _M0EPC16string10StringViewPC28internal7strconv12fold__digitsGlE(s, x, (digit, acc) => BigInt.asUintN(64, BigInt.asUintN(64, acc * 10n) + BigInt.asUintN(64, BigInt(digit >>> 0))));
}
function _M0FPC28internal7strconv20try__parse__19digits(s, x) {
  let x$2 = x;
  let len = 0;
  let _tmp$2 = s;
  while (true) {
    const s$2 = _tmp$2;
    let s$3;
    _L: {
      if ((s$2.end - s$2.start | 0) >= 1) {
        const _x = s$2.str.charCodeAt(s$2.start);
        if (_x >= 48 && _x <= 57) {
          const _x$2 = new _M0TPC16string10StringView(s$2.str, s$2.start + 1 | 0, s$2.end);
          if (BigInt.asUintN(64, x$2) < BigInt.asUintN(64, _M0FPC28internal7strconv17min__19digit__int)) {
            len = len + 1 | 0;
            x$2 = BigInt.asUintN(64, BigInt.asUintN(64, x$2 * 10n) + BigInt.asUintN(64, BigInt((_x - 48 | 0) >>> 0)));
            _tmp$2 = _x$2;
            continue;
          } else {
            s$3 = s$2;
            break _L;
          }
        } else {
          if (_x === 95) {
            const _x$2 = new _M0TPC16string10StringView(s$2.str, s$2.start + 1 | 0, s$2.end);
            _tmp$2 = _x$2;
            continue;
          } else {
            s$3 = s$2;
            break _L;
          }
        }
      } else {
        s$3 = s$2;
        break _L;
      }
    }
    return { _0: s$3, _1: x$2, _2: len };
  }
}
function _M0FPC28internal7strconv17parse__scientific(s) {
  let s$2 = s;
  let neg_exp = false;
  let rest;
  let ch;
  _L: {
    _L$2: {
      const _bind = s$2;
      if ((_bind.end - _bind.start | 0) >= 1) {
        const _x = _bind.str.charCodeAt(_bind.start);
        switch (_x) {
          case 43: {
            const _x$2 = new _M0TPC16string10StringView(_bind.str, _bind.start + 1 | 0, _bind.end);
            rest = _x$2;
            ch = _x;
            break _L$2;
          }
          case 45: {
            const _x$3 = new _M0TPC16string10StringView(_bind.str, _bind.start + 1 | 0, _bind.end);
            rest = _x$3;
            ch = _x;
            break _L$2;
          }
        }
      }
      break _L;
    }
    neg_exp = ch === 45;
    s$2 = rest;
  }
  _L$2: {
    const _bind = s$2;
    if ((_bind.end - _bind.start | 0) >= 1) {
      const _x = _bind.str.charCodeAt(_bind.start);
      if (_x >= 48 && _x <= 57) {
        const _bind$2 = _M0EPC16string10StringViewPC28internal7strconv12fold__digitsGlE(s$2, _M0FPC28internal7strconv17parse__scientificN8exp__numS1350, (digit, exp_num) => BigInt.asIntN(64, exp_num) < BigInt.asIntN(64, 65536n) ? BigInt.asUintN(64, BigInt.asUintN(64, 10n * exp_num) + BigInt.asUintN(64, BigInt(digit))) : exp_num);
        const _s = _bind$2._0;
        const _exp_num = _bind$2._1;
        return neg_exp ? { _0: _s, _1: BigInt.asUintN(64, -_exp_num) } : { _0: _s, _1: _exp_num };
      } else {
        break _L$2;
      }
    } else {
      break _L$2;
    }
  }
  return undefined;
}
function _M0FPC28internal7strconv13parse__number(s) {
  let s$2;
  let negative;
  _L: {
    let rest;
    _L$2: {
      if ((s.end - s.start | 0) >= 1) {
        const _x = s.str.charCodeAt(s.start);
        switch (_x) {
          case 45: {
            const _x$2 = new _M0TPC16string10StringView(s.str, s.start + 1 | 0, s.end);
            s$2 = _x$2;
            negative = true;
            break _L;
          }
          case 43: {
            const _x$3 = new _M0TPC16string10StringView(s.str, s.start + 1 | 0, s.end);
            rest = _x$3;
            break _L$2;
          }
          default: {
            rest = s;
            break _L$2;
          }
        }
      } else {
        rest = s;
        break _L$2;
      }
    }
    s$2 = rest;
    negative = false;
    break _L;
  }
  if ((s$2.end - s$2.start | 0) === 0) {
    return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(undefined);
  }
  const _bind = _M0FPC28internal7strconv13parse__digits(s$2, 0n);
  const _s = _bind._0;
  const _mantissa = _bind._1;
  const _consumed = _bind._2;
  let mantissa = _mantissa;
  let s$3 = _s;
  let n_digits = _consumed;
  let n_after_dot = 0;
  let exponent = 0n;
  const _bind$2 = s$3;
  if ((_bind$2.end - _bind$2.start | 0) >= 1) {
    const _x = _bind$2.str.charCodeAt(_bind$2.start);
    if (_x === 46) {
      const _x$2 = new _M0TPC16string10StringView(_bind$2.str, _bind$2.start + 1 | 0, _bind$2.end);
      s$3 = _x$2;
      const _bind$3 = _M0FPC28internal7strconv13parse__digits(s$3, mantissa);
      const _new_s = _bind$3._0;
      const _new_mantissa = _bind$3._1;
      const _consumed_digit = _bind$3._2;
      s$3 = _new_s;
      mantissa = _new_mantissa;
      n_after_dot = _consumed_digit;
      exponent = BigInt.asUintN(64, -BigInt.asUintN(64, BigInt(n_after_dot)));
    }
  }
  n_digits = n_digits + n_after_dot | 0;
  if (n_digits === 0) {
    return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(undefined);
  }
  let exp_number = 0n;
  let rest;
  _L$2: {
    _L$3: {
      const _bind$3 = s$3;
      if ((_bind$3.end - _bind$3.start | 0) >= 1) {
        const _x = _bind$3.str.charCodeAt(_bind$3.start);
        switch (_x) {
          case 101: {
            const _x$2 = new _M0TPC16string10StringView(_bind$3.str, _bind$3.start + 1 | 0, _bind$3.end);
            rest = _x$2;
            break _L$3;
          }
          case 69: {
            const _x$3 = new _M0TPC16string10StringView(_bind$3.str, _bind$3.start + 1 | 0, _bind$3.end);
            rest = _x$3;
            break _L$3;
          }
        }
      }
      break _L$2;
    }
    const _bind$3 = _M0FPC28internal7strconv17parse__scientific(rest);
    let _bind$4;
    if (_bind$3 === undefined) {
      return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(undefined);
    } else {
      const _Some = _bind$3;
      _bind$4 = _Some;
    }
    const _new_s = _bind$4._0;
    const _exp_number_val = _bind$4._1;
    s$3 = _new_s;
    exp_number = _exp_number_val;
    exponent = BigInt.asUintN(64, exponent + exp_number);
  }
  const _bind$3 = s$3;
  if ((_bind$3.end - _bind$3.start | 0) === 0) {
    if (n_digits <= 19) {
      return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(new _M0TPC28internal7strconv6Number(exponent, mantissa, negative, false));
    }
    n_digits = n_digits - 19 | 0;
    let many_digits = false;
    let _tmp$2 = s.str;
    let _tmp$3 = s.start;
    let _tmp$4 = s.end;
    _L$3: while (true) {
      const s_str = _tmp$2;
      const s_start = _tmp$3;
      const s_end = _tmp$4;
      _L$4: {
        let rest$2;
        let ch;
        _L$5: {
          if ((s_end - s_start | 0) >= 1) {
            const _x = s_str.charCodeAt(s_start);
            switch (_x) {
              case 48: {
                const _x$2 = new _M0TPC16string10StringView(s_str, s_start + 1 | 0, s_end);
                rest$2 = _x$2;
                ch = _x;
                break _L$5;
              }
              case 46: {
                const _x$3 = new _M0TPC16string10StringView(s_str, s_start + 1 | 0, s_end);
                rest$2 = _x$3;
                ch = _x;
                break _L$5;
              }
              default: {
                break _L$4;
              }
            }
          } else {
            break _L$4;
          }
        }
        n_digits = n_digits - ((ch - 46 | 0) / 2 | 0) | 0;
        _tmp$2 = rest$2.str;
        _tmp$3 = rest$2.start;
        _tmp$4 = rest$2.end;
        continue;
      }
      break;
    }
    if (n_digits > 0) {
      many_digits = true;
      mantissa = 0n;
      const _bind$4 = _M0FPC28internal7strconv20try__parse__19digits(s, mantissa);
      const _s$2 = _bind$4._0;
      const _new_mantissa = _bind$4._1;
      const _consumed_digit = _bind$4._2;
      mantissa = _new_mantissa;
      let _tmp$5;
      if (BigInt.asUintN(64, mantissa) >= BigInt.asUintN(64, _M0FPC28internal7strconv17min__19digit__int)) {
        _tmp$5 = _consumed_digit;
      } else {
        if (_M0MPC16string6String24char__length__ge_2einner(_s$2.str, 1, _s$2.start, _s$2.end)) {
          const _tmp$6 = _s$2.str;
          const _bind$5 = _M0MPC16string6String29offset__of__nth__char_2einner(_s$2.str, 1, _s$2.start, _s$2.end);
          let _tmp$7;
          if (_bind$5 === undefined) {
            _tmp$7 = _s$2.end;
          } else {
            const _Some = _bind$5;
            _tmp$7 = _Some;
          }
          const _x = new _M0TPC16string10StringView(_tmp$6, _tmp$7, _s$2.end);
          const _bind$6 = _M0FPC28internal7strconv20try__parse__19digits(_x, mantissa);
          const _new_mantissa$2 = _bind$6._1;
          const _consumed_digit$2 = _bind$6._2;
          mantissa = _new_mantissa$2;
          _tmp$5 = _consumed_digit$2;
        } else {
          return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(undefined);
        }
      }
      exponent = BigInt.asUintN(64, BigInt(_tmp$5));
      exponent = BigInt.asUintN(64, exponent + exp_number);
    }
    return new _M0DTPC16result6ResultGORPC28internal7strconv6NumberRPC15error5ErrorE2Ok(new _M0TPC28internal7strconv6Number(exponent, mantissa, negative, many_digits));
  } else {
    return _M0FPC28internal7strconv11syntax__errGORPC28internal7strconv6NumberE();
  }
}
function _M0FPC28internal7strconv15parse__inf__nan(rest) {
  let pos;
  let rest$2;
  _L: {
    let rest$3;
    _L$2: {
      if ((rest.end - rest.start | 0) >= 1) {
        const _x = rest.str.charCodeAt(rest.start);
        switch (_x) {
          case 45: {
            const _x$2 = new _M0TPC16string10StringView(rest.str, rest.start + 1 | 0, rest.end);
            pos = false;
            rest$2 = _x$2;
            break _L;
          }
          case 43: {
            const _x$3 = new _M0TPC16string10StringView(rest.str, rest.start + 1 | 0, rest.end);
            rest$3 = _x$3;
            break _L$2;
          }
          default: {
            rest$3 = rest;
            break _L$2;
          }
        }
      } else {
        rest$3 = rest;
        break _L$2;
      }
    }
    pos = true;
    rest$2 = rest$3;
    break _L;
  }
  let _cursor_305 = 0;
  const _input_end_307 = rest$2.end - rest$2.start | 0;
  let _accept_state_308 = -1;
  let _match_end_309 = -1;
  let _labelled_block_result;
  _L$2: {
    let _labelled_block_result$2;
    _L$3: {
      if ((_cursor_305 + 2 | 0) < _input_end_307) {
        let _labelled_block_result$3;
        _L$4: {
          let _labelled_block_result$4;
          _L$5: {
            const _next_char_330 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
            _cursor_305 = _cursor_305 + 1 | 0;
            if (_next_char_330 < 79) {
              if (_next_char_330 < 74) {
                if (_next_char_330 < 73) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$3 = undefined;
                  break _L$4;
                }
              } else {
                if (_next_char_330 > 77) {
                  _labelled_block_result$4 = undefined;
                  break _L$5;
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            } else {
              if (_next_char_330 > 104) {
                if (_next_char_330 < 110) {
                  if (_next_char_330 < 106) {
                    _labelled_block_result$3 = undefined;
                    break _L$4;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  if (_next_char_330 > 110) {
                    _labelled_block_result = undefined;
                    break _L$2;
                  } else {
                    _labelled_block_result$4 = undefined;
                    break _L$5;
                  }
                }
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
          }
          let _labelled_block_result$5;
          _L$6: {
            const _next_char_328 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
            _cursor_305 = _cursor_305 + 1 | 0;
            if (_next_char_328 < 66) {
              if (_next_char_328 < 65) {
                _labelled_block_result = undefined;
                break _L$2;
              } else {
                _labelled_block_result$5 = undefined;
                break _L$6;
              }
            } else {
              if (_next_char_328 > 96) {
                if (_next_char_328 < 98) {
                  _labelled_block_result$5 = undefined;
                  break _L$6;
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
          }
          let _labelled_block_result$6;
          _L$7: {
            const _next_char_326 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
            _cursor_305 = _cursor_305 + 1 | 0;
            if (_next_char_326 < 79) {
              if (_next_char_326 < 78) {
                _labelled_block_result = undefined;
                break _L$2;
              } else {
                _labelled_block_result$6 = undefined;
                break _L$7;
              }
            } else {
              if (_next_char_326 > 109) {
                if (_next_char_326 < 111) {
                  _labelled_block_result$6 = undefined;
                  break _L$7;
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
          }
          if (_cursor_305 < _input_end_307) {
            _labelled_block_result = undefined;
            break _L$2;
          } else {
            _accept_state_308 = 0;
            _match_end_309 = _cursor_305;
            _labelled_block_result = undefined;
            break _L$2;
          }
        }
        let _labelled_block_result$4;
        _L$5: {
          const _next_char_324 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
          _cursor_305 = _cursor_305 + 1 | 0;
          if (_next_char_324 < 79) {
            if (_next_char_324 < 78) {
              _labelled_block_result = undefined;
              break _L$2;
            } else {
              _labelled_block_result$4 = undefined;
              break _L$5;
            }
          } else {
            if (_next_char_324 > 109) {
              if (_next_char_324 < 111) {
                _labelled_block_result$4 = undefined;
                break _L$5;
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            } else {
              _labelled_block_result = undefined;
              break _L$2;
            }
          }
        }
        let _labelled_block_result$5;
        _L$6: {
          const _next_char_322 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
          _cursor_305 = _cursor_305 + 1 | 0;
          if (_next_char_322 < 71) {
            if (_next_char_322 < 70) {
              _labelled_block_result = undefined;
              break _L$2;
            } else {
              _labelled_block_result$5 = undefined;
              break _L$6;
            }
          } else {
            if (_next_char_322 > 101) {
              if (_next_char_322 < 103) {
                _labelled_block_result$5 = undefined;
                break _L$6;
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            } else {
              _labelled_block_result = undefined;
              break _L$2;
            }
          }
        }
        if (_cursor_305 < _input_end_307) {
          let _labelled_block_result$6;
          _L$7: {
            const _next_char_320 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
            _cursor_305 = _cursor_305 + 1 | 0;
            if (_next_char_320 < 74) {
              if (_next_char_320 < 73) {
                _labelled_block_result = undefined;
                break _L$2;
              } else {
                _labelled_block_result$6 = undefined;
                break _L$7;
              }
            } else {
              if (_next_char_320 > 104) {
                if (_next_char_320 < 106) {
                  _labelled_block_result$6 = undefined;
                  break _L$7;
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
          }
          if ((_cursor_305 + 3 | 0) < _input_end_307) {
            let _labelled_block_result$7;
            _L$8: {
              const _next_char_318 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
              _cursor_305 = _cursor_305 + 1 | 0;
              if (_next_char_318 < 79) {
                if (_next_char_318 < 78) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$7 = undefined;
                  break _L$8;
                }
              } else {
                if (_next_char_318 > 109) {
                  if (_next_char_318 < 111) {
                    _labelled_block_result$7 = undefined;
                    break _L$8;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            }
            let _labelled_block_result$8;
            _L$9: {
              const _next_char_316 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
              _cursor_305 = _cursor_305 + 1 | 0;
              if (_next_char_316 < 74) {
                if (_next_char_316 < 73) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$8 = undefined;
                  break _L$9;
                }
              } else {
                if (_next_char_316 > 104) {
                  if (_next_char_316 < 106) {
                    _labelled_block_result$8 = undefined;
                    break _L$9;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            }
            let _labelled_block_result$9;
            _L$10: {
              const _next_char_314 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
              _cursor_305 = _cursor_305 + 1 | 0;
              if (_next_char_314 < 85) {
                if (_next_char_314 < 84) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$9 = undefined;
                  break _L$10;
                }
              } else {
                if (_next_char_314 > 115) {
                  if (_next_char_314 < 117) {
                    _labelled_block_result$9 = undefined;
                    break _L$10;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            }
            let _labelled_block_result$10;
            _L$11: {
              const _next_char_312 = rest$2.str.charCodeAt(rest$2.start + _cursor_305 | 0);
              _cursor_305 = _cursor_305 + 1 | 0;
              if (_next_char_312 < 90) {
                if (_next_char_312 < 89) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$10 = undefined;
                  break _L$11;
                }
              } else {
                if (_next_char_312 > 120) {
                  if (_next_char_312 < 122) {
                    _labelled_block_result$10 = undefined;
                    break _L$11;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            }
            if (_cursor_305 < _input_end_307) {
              _labelled_block_result = undefined;
              break _L$2;
            } else {
              _labelled_block_result$2 = undefined;
              break _L$3;
            }
          } else {
            _labelled_block_result = undefined;
            break _L$2;
          }
        } else {
          _labelled_block_result$2 = undefined;
          break _L$3;
        }
      } else {
        _labelled_block_result = undefined;
        break _L$2;
      }
    }
    _accept_state_308 = 1;
    _match_end_309 = _cursor_305;
    _labelled_block_result = undefined;
    break _L$2;
  }
  const _bind = _accept_state_308;
  switch (_bind) {
    case 0: {
      return new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(_M0FPC16double14not__a__number);
    }
    case 1: {
      return pos ? new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(_M0FPC16double8infinity) : new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(_M0FPC16double13neg__infinity);
    }
    default: {
      return _M0FPC28internal7strconv11syntax__errGdE();
    }
  }
}
function _M0FPC28internal7strconv12checked__mul(a, b) {
  if (BigInt.asUintN(64, a) === BigInt.asUintN(64, 0n) || BigInt.asUintN(64, b) === BigInt.asUintN(64, 0n)) {
    return _M0FPC28internal7strconv12checked__mulN6constrS1478;
  }
  if (BigInt.asUintN(64, a) === BigInt.asUintN(64, 1n)) {
    return b;
  }
  if (BigInt.asUintN(64, b) === BigInt.asUintN(64, 1n)) {
    return a;
  }
  if ($i64_clz(b) === 0 || $i64_clz(a) === 0) {
    return undefined;
  }
  if (b === 0n) {
    $panic();
  }
  const quotient = BigInt.asUintN(64, BigInt.asUintN(64, 18446744073709551615n) / BigInt.asUintN(64, b));
  if (BigInt.asUintN(64, a) > BigInt.asUintN(64, quotient)) {
    return undefined;
  }
  return BigInt.asUintN(64, a * b);
}
function _M0FPC28internal7strconv19overflow__threshold(base, neg) {
  if (!neg) {
    if (base === 10) {
      return 922337203685477581n;
    } else {
      if (base === 16) {
        return 576460752303423488n;
      } else {
        const _tmp$2 = BigInt.asUintN(64, BigInt(base));
        if (_tmp$2 === 0n) {
          $panic();
        }
        return BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asIntN(64, 9223372036854775807n) / BigInt.asIntN(64, _tmp$2)) + 1n);
      }
    }
  } else {
    if (base === 10) {
      return 17524406870024074036n;
    } else {
      if (base === 16) {
        return 17870283321406128128n;
      } else {
        const _tmp$2 = BigInt.asUintN(64, BigInt(base));
        if (_tmp$2 === 0n) {
          $panic();
        }
        return BigInt.asUintN(64, BigInt.asIntN(64, 9223372036854775808n) / BigInt.asIntN(64, _tmp$2));
      }
    }
  }
}
function _M0FPC28internal7strconv20parse__int64_2einner(str, radix) {
  if (_M0IP016_24default__implPB2Eq10not__equalGRPC16string10StringViewE(str, _M0FPC28internal7strconv20parse__int64_2einnerN6recordS1484)) {
    let neg;
    let rest;
    _L: {
      let rest$2;
      _L$2: {
        if ((str.end - str.start | 0) >= 1) {
          const _x = str.str.charCodeAt(str.start);
          switch (_x) {
            case 43: {
              const _x$2 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
              neg = false;
              rest = _x$2;
              break _L;
            }
            case 45: {
              const _x$3 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
              neg = true;
              rest = _x$3;
              break _L;
            }
            default: {
              rest$2 = str;
              break _L$2;
            }
          }
        } else {
          rest$2 = str;
          break _L$2;
        }
      }
      neg = false;
      rest = rest$2;
      break _L;
    }
    const _bind = _M0FPC28internal7strconv25check__and__consume__base(rest, radix);
    let _bind$2;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _bind$2 = _ok._0;
    } else {
      return _bind;
    }
    const _num_base = _bind$2._0;
    const _rest = _bind$2._1;
    const _allow_underscore = _bind$2._2;
    const overflow_threshold = _M0FPC28internal7strconv19overflow__threshold(_num_base, neg);
    let has_digit;
    if ((_rest.end - _rest.start | 0) >= 1) {
      const _x = _rest.str.charCodeAt(_rest.start);
      if (_x >= 48 && _x <= 57) {
        has_digit = true;
      } else {
        if (_x >= 97 && _x <= 122) {
          has_digit = true;
        } else {
          if (_x >= 65 && _x <= 90) {
            has_digit = true;
          } else {
            if ((_rest.end - _rest.start | 0) >= 2) {
              if (_x === 95) {
                const _x$2 = _rest.str.charCodeAt(_rest.start + 1 | 0);
                has_digit = _x$2 >= 48 && _x$2 <= 57 ? true : _x$2 >= 97 && _x$2 <= 122 ? true : _x$2 >= 65 && _x$2 <= 90;
              } else {
                has_digit = false;
              }
            } else {
              has_digit = false;
            }
          }
        }
      }
    } else {
      has_digit = false;
    }
    if (has_digit) {
      let _break_value;
      _L$2: {
        let _tmp$2 = _rest;
        let _tmp$3 = 0n;
        let _tmp$4 = _allow_underscore;
        while (true) {
          const rest$2 = _tmp$2;
          const acc = _tmp$3;
          const allow_underscore = _tmp$4;
          let acc$2;
          let rest$3;
          let c;
          _L$3: {
            _L$4: {
              if ((rest$2.end - rest$2.start | 0) === 1) {
                const _x = rest$2.str.charCodeAt(rest$2.start);
                if (_x === 95) {
                  const _bind$3 = _M0FPC28internal7strconv11syntax__errGuE();
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    _ok._0;
                  } else {
                    return _bind$3;
                  }
                } else {
                  const _c = _M0MPC16string6String16unsafe__char__at(rest$2.str, _M0MPC16string6String29offset__of__nth__char_2einner(rest$2.str, 0, rest$2.start, rest$2.end));
                  const _tmp$5 = rest$2.str;
                  const _bind$3 = _M0MPC16string6String29offset__of__nth__char_2einner(rest$2.str, 1, rest$2.start, rest$2.end);
                  let _tmp$6;
                  if (_bind$3 === undefined) {
                    _tmp$6 = rest$2.end;
                  } else {
                    const _Some = _bind$3;
                    _tmp$6 = _Some;
                  }
                  const _x$2 = new _M0TPC16string10StringView(_tmp$5, _tmp$6, rest$2.end);
                  acc$2 = acc;
                  rest$3 = _x$2;
                  c = _c;
                  break _L$4;
                }
              } else {
                if ((rest$2.end - rest$2.start | 0) >= 1) {
                  const _x = rest$2.str.charCodeAt(rest$2.start);
                  if (_x === 95) {
                    if (allow_underscore === false) {
                      const _bind$3 = _M0FPC28internal7strconv11syntax__errGuE();
                      if (_bind$3.$tag === 1) {
                        const _ok = _bind$3;
                        _ok._0;
                      } else {
                        return _bind$3;
                      }
                    } else {
                      const _x$2 = new _M0TPC16string10StringView(rest$2.str, rest$2.start + 1 | 0, rest$2.end);
                      _tmp$2 = _x$2;
                      _tmp$4 = false;
                      continue;
                    }
                  } else {
                    const _c = _M0MPC16string6String16unsafe__char__at(rest$2.str, _M0MPC16string6String29offset__of__nth__char_2einner(rest$2.str, 0, rest$2.start, rest$2.end));
                    const _tmp$5 = rest$2.str;
                    const _bind$3 = _M0MPC16string6String29offset__of__nth__char_2einner(rest$2.str, 1, rest$2.start, rest$2.end);
                    let _tmp$6;
                    if (_bind$3 === undefined) {
                      _tmp$6 = rest$2.end;
                    } else {
                      const _Some = _bind$3;
                      _tmp$6 = _Some;
                    }
                    const _x$2 = new _M0TPC16string10StringView(_tmp$5, _tmp$6, rest$2.end);
                    acc$2 = acc;
                    rest$3 = _x$2;
                    c = _c;
                    break _L$4;
                  }
                } else {
                  _break_value = acc;
                  break _L$2;
                }
              }
              break _L$3;
            }
            const c$2 = c;
            let d;
            if (c$2 >= 48 && c$2 <= 57) {
              d = c$2 - 48 | 0;
            } else {
              if (c$2 >= 97 && c$2 <= 122) {
                d = c$2 + -87 | 0;
              } else {
                if (c$2 >= 65 && c$2 <= 90) {
                  d = c$2 + -55 | 0;
                } else {
                  const _bind$3 = _M0FPC28internal7strconv11syntax__errGiE();
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    d = _ok._0;
                  } else {
                    return _bind$3;
                  }
                }
              }
            }
            if (d < _num_base) {
              if (neg) {
                if (BigInt.asIntN(64, acc$2) >= BigInt.asIntN(64, overflow_threshold)) {
                  const next_acc = BigInt.asUintN(64, BigInt.asUintN(64, acc$2 * BigInt.asUintN(64, BigInt(_num_base))) - BigInt.asUintN(64, BigInt(d)));
                  if (BigInt.asIntN(64, next_acc) <= BigInt.asIntN(64, acc$2)) {
                    _tmp$2 = rest$3;
                    _tmp$3 = next_acc;
                    _tmp$4 = true;
                    continue;
                  } else {
                    const _bind$3 = _M0FPC28internal7strconv10range__errGuE();
                    if (_bind$3.$tag === 1) {
                      const _ok = _bind$3;
                      _ok._0;
                    } else {
                      return _bind$3;
                    }
                  }
                } else {
                  const _bind$3 = _M0FPC28internal7strconv10range__errGuE();
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    _ok._0;
                  } else {
                    return _bind$3;
                  }
                }
              } else {
                if (BigInt.asIntN(64, acc$2) < BigInt.asIntN(64, overflow_threshold)) {
                  const next_acc = BigInt.asUintN(64, BigInt.asUintN(64, acc$2 * BigInt.asUintN(64, BigInt(_num_base))) + BigInt.asUintN(64, BigInt(d)));
                  if (BigInt.asIntN(64, next_acc) >= BigInt.asIntN(64, acc$2)) {
                    _tmp$2 = rest$3;
                    _tmp$3 = next_acc;
                    _tmp$4 = true;
                    continue;
                  } else {
                    const _bind$3 = _M0FPC28internal7strconv10range__errGuE();
                    if (_bind$3.$tag === 1) {
                      const _ok = _bind$3;
                      _ok._0;
                    } else {
                      return _bind$3;
                    }
                  }
                } else {
                  const _bind$3 = _M0FPC28internal7strconv10range__errGuE();
                  if (_bind$3.$tag === 1) {
                    const _ok = _bind$3;
                    _ok._0;
                  } else {
                    return _bind$3;
                  }
                }
              }
            } else {
              const _bind$3 = _M0FPC28internal7strconv11syntax__errGuE();
              if (_bind$3.$tag === 1) {
                const _ok = _bind$3;
                _ok._0;
              } else {
                return _bind$3;
              }
            }
          }
          continue;
        }
      }
      return new _M0DTPC16result6ResultGlRPC15error5ErrorE2Ok(_break_value);
    } else {
      return _M0FPC28internal7strconv11syntax__errGlE();
    }
  } else {
    return _M0FPC28internal7strconv11syntax__errGlE();
  }
}
function _M0FPC28internal7strconv18parse__int_2einner(str, radix) {
  const _bind = _M0FPC28internal7strconv20parse__int64_2einner(str, radix);
  let n;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    n = _ok._0;
  } else {
    return _bind;
  }
  if (BigInt.asIntN(64, n) < BigInt.asIntN(64, 18446744071562067968n) || BigInt.asIntN(64, n) > BigInt.asIntN(64, 2147483647n)) {
    const _bind$2 = _M0FPC28internal7strconv10range__errGuE();
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      _ok._0;
    } else {
      return _bind$2;
    }
  }
  return new _M0DTPC16result6ResultGiRPC15error5ErrorE2Ok(Number(BigInt.asIntN(32, n)) | 0);
}
function _M0FPC28internal7strconv17check__underscore(str) {
  if (_M0MPC16string10StringView20contains__code__unit(str, 95)) {
    let rest;
    if ((str.end - str.start | 0) >= 1) {
      const _x = str.str.charCodeAt(str.start);
      switch (_x) {
        case 43: {
          const _x$2 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
          rest = _x$2;
          break;
        }
        case 45: {
          const _x$3 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
          rest = _x$3;
          break;
        }
        default: {
          rest = str;
        }
      }
    } else {
      rest = str;
    }
    let rest$2;
    let allow_underscore;
    let hex;
    _L: {
      let _cursor_223 = 0;
      const _input_end_225 = rest.end - rest.start | 0;
      let _accept_state_226 = -1;
      let _match_end_227 = -1;
      let _labelled_block_result;
      _L$2: {
        if ((_cursor_223 + 1 | 0) < _input_end_225) {
          if (rest.str.charCodeAt(rest.start + _cursor_223 | 0) === 48) {
            _cursor_223 = _cursor_223 + 1 | 0;
            let _labelled_block_result$2;
            _L$3: {
              let _labelled_block_result$3;
              _L$4: {
                let _labelled_block_result$4;
                _L$5: {
                  const _next_char_229 = rest.str.charCodeAt(rest.start + _cursor_223 | 0);
                  _cursor_223 = _cursor_223 + 1 | 0;
                  if (_next_char_229 < 89) {
                    if (_next_char_229 < 79) {
                      if (_next_char_229 === 66) {
                        _labelled_block_result$2 = undefined;
                        break _L$3;
                      } else {
                        _labelled_block_result = undefined;
                        break _L$2;
                      }
                    } else {
                      if (_next_char_229 > 79) {
                        if (_next_char_229 < 88) {
                          _labelled_block_result = undefined;
                          break _L$2;
                        } else {
                          _labelled_block_result$4 = undefined;
                          break _L$5;
                        }
                      } else {
                        _labelled_block_result$3 = undefined;
                        break _L$4;
                      }
                    }
                  } else {
                    if (_next_char_229 > 97) {
                      if (_next_char_229 < 112) {
                        if (_next_char_229 < 99) {
                          _labelled_block_result$2 = undefined;
                          break _L$3;
                        } else {
                          if (_next_char_229 > 110) {
                            _labelled_block_result$3 = undefined;
                            break _L$4;
                          } else {
                            _labelled_block_result = undefined;
                            break _L$2;
                          }
                        }
                      } else {
                        if (_next_char_229 > 119) {
                          if (_next_char_229 < 121) {
                            _labelled_block_result$4 = undefined;
                            break _L$5;
                          } else {
                            _labelled_block_result = undefined;
                            break _L$2;
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L$2;
                        }
                      }
                    } else {
                      _labelled_block_result = undefined;
                      break _L$2;
                    }
                  }
                }
                _accept_state_226 = 2;
                _match_end_227 = _cursor_223;
                _labelled_block_result = undefined;
                break _L$2;
              }
              _accept_state_226 = 1;
              _match_end_227 = _cursor_223;
              _labelled_block_result = undefined;
              break _L$2;
            }
            _accept_state_226 = 0;
            _match_end_227 = _cursor_223;
            _labelled_block_result = undefined;
            break _L$2;
          } else {
            _labelled_block_result = undefined;
            break _L$2;
          }
        } else {
          _labelled_block_result = undefined;
          break _L$2;
        }
      }
      const _bind = _accept_state_226;
      switch (_bind) {
        case 2: {
          const rest$3 = _M0MPC16string10StringView12unsafe__view(rest, _match_end_227, _input_end_225);
          rest$2 = rest$3;
          allow_underscore = true;
          hex = true;
          break _L;
        }
        case 1: {
          const rest$4 = _M0MPC16string10StringView12unsafe__view(rest, _match_end_227, _input_end_225);
          rest$2 = rest$4;
          allow_underscore = true;
          hex = false;
          break _L;
        }
        case 0: {
          const rest$5 = _M0MPC16string10StringView12unsafe__view(rest, _match_end_227, _input_end_225);
          rest$2 = rest$5;
          allow_underscore = true;
          hex = false;
          break _L;
        }
        default: {
          rest$2 = rest;
          allow_underscore = false;
          hex = false;
          break _L;
        }
      }
    }
    let _tmp$2 = rest$2.str;
    let _tmp$3 = rest$2.start;
    let _tmp$4 = rest$2.end;
    let _tmp$5 = allow_underscore;
    let _tmp$6 = false;
    while (true) {
      const rest_str = _tmp$2;
      const rest_start = _tmp$3;
      const rest_end = _tmp$4;
      const allow_underscore$2 = _tmp$5;
      const follow_underscore = _tmp$6;
      let rest$3;
      _L$2: {
        _L$3: {
          let rest$4;
          _L$4: {
            _L$5: {
              let rest$5;
              _L$6: {
                let rest$6;
                _L$7: {
                  if ((rest_end - rest_start | 0) === 0) {
                    return true;
                  } else {
                    if ((rest_end - rest_start | 0) === 1) {
                      const _x = rest_str.charCodeAt(rest_start);
                      if (_x === 95) {
                        return false;
                      } else {
                        if (_x >= 48 && _x <= 57) {
                          const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                          rest$6 = _x$2;
                          break _L$7;
                        } else {
                          if (_x >= 97 && _x <= 102) {
                            const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                            if (hex) {
                              rest$5 = _x$2;
                              break _L$6;
                            } else {
                              if (_x === 101) {
                                if (follow_underscore === true) {
                                  break _L$5;
                                } else {
                                  rest$4 = _x$2;
                                  break _L$4;
                                }
                              } else {
                                if (follow_underscore === true) {
                                  break _L$3;
                                } else {
                                  rest$3 = _x$2;
                                  break _L$2;
                                }
                              }
                            }
                          } else {
                            if (_x >= 65 && _x <= 70) {
                              const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                              if (hex) {
                                rest$5 = _x$2;
                                break _L$6;
                              } else {
                                if (_x === 69) {
                                  if (follow_underscore === true) {
                                    break _L$5;
                                  } else {
                                    rest$4 = _x$2;
                                    break _L$4;
                                  }
                                } else {
                                  if (follow_underscore === true) {
                                    break _L$3;
                                  } else {
                                    rest$3 = _x$2;
                                    break _L$2;
                                  }
                                }
                              }
                            } else {
                              if (_x === 46) {
                                if (follow_underscore === true) {
                                  break _L$5;
                                } else {
                                  const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                  rest$4 = _x$2;
                                  break _L$4;
                                }
                              } else {
                                if (_x === 43) {
                                  if (follow_underscore === true) {
                                    break _L$5;
                                  } else {
                                    const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                    rest$4 = _x$2;
                                    break _L$4;
                                  }
                                } else {
                                  if (_x === 45) {
                                    if (follow_underscore === true) {
                                      break _L$5;
                                    } else {
                                      const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                      rest$4 = _x$2;
                                      break _L$4;
                                    }
                                  } else {
                                    if (follow_underscore === true) {
                                      break _L$3;
                                    } else {
                                      const _bind = _M0MPC16string6String29offset__of__nth__char_2einner(rest_str, 1, rest_start, rest_end);
                                      let _tmp$7;
                                      if (_bind === undefined) {
                                        _tmp$7 = rest_end;
                                      } else {
                                        const _Some = _bind;
                                        _tmp$7 = _Some;
                                      }
                                      const _x$2 = new _M0TPC16string10StringView(rest_str, _tmp$7, rest_end);
                                      rest$3 = _x$2;
                                      break _L$2;
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    } else {
                      const _x = rest_str.charCodeAt(rest_start);
                      if (_x === 95) {
                        if (allow_underscore$2 === false) {
                          return false;
                        } else {
                          const _bind = rest_start + 1 | 0;
                          _tmp$3 = _bind;
                          _tmp$5 = false;
                          _tmp$6 = true;
                          continue;
                        }
                      } else {
                        if (_x >= 48 && _x <= 57) {
                          const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                          rest$6 = _x$2;
                          break _L$7;
                        } else {
                          if (_x >= 97 && _x <= 102) {
                            const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                            if (hex) {
                              rest$5 = _x$2;
                              break _L$6;
                            } else {
                              if (_x === 101) {
                                if (follow_underscore === true) {
                                  break _L$5;
                                } else {
                                  rest$4 = _x$2;
                                  break _L$4;
                                }
                              } else {
                                if (follow_underscore === true) {
                                  break _L$3;
                                } else {
                                  rest$3 = _x$2;
                                  break _L$2;
                                }
                              }
                            }
                          } else {
                            if (_x >= 65 && _x <= 70) {
                              const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                              if (hex) {
                                rest$5 = _x$2;
                                break _L$6;
                              } else {
                                if (_x === 69) {
                                  if (follow_underscore === true) {
                                    break _L$5;
                                  } else {
                                    rest$4 = _x$2;
                                    break _L$4;
                                  }
                                } else {
                                  if (follow_underscore === true) {
                                    break _L$3;
                                  } else {
                                    rest$3 = _x$2;
                                    break _L$2;
                                  }
                                }
                              }
                            } else {
                              if (_x === 46) {
                                if (follow_underscore === true) {
                                  break _L$5;
                                } else {
                                  const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                  rest$4 = _x$2;
                                  break _L$4;
                                }
                              } else {
                                if (_x === 43) {
                                  if (follow_underscore === true) {
                                    break _L$5;
                                  } else {
                                    const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                    rest$4 = _x$2;
                                    break _L$4;
                                  }
                                } else {
                                  if (_x === 45) {
                                    if (follow_underscore === true) {
                                      break _L$5;
                                    } else {
                                      const _x$2 = new _M0TPC16string10StringView(rest_str, rest_start + 1 | 0, rest_end);
                                      rest$4 = _x$2;
                                      break _L$4;
                                    }
                                  } else {
                                    if (follow_underscore === true) {
                                      break _L$3;
                                    } else {
                                      const _bind = _M0MPC16string6String29offset__of__nth__char_2einner(rest_str, 1, rest_start, rest_end);
                                      let _tmp$7;
                                      if (_bind === undefined) {
                                        _tmp$7 = rest_end;
                                      } else {
                                        const _Some = _bind;
                                        _tmp$7 = _Some;
                                      }
                                      const _x$2 = new _M0TPC16string10StringView(rest_str, _tmp$7, rest_end);
                                      rest$3 = _x$2;
                                      break _L$2;
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                }
                _tmp$2 = rest$6.str;
                _tmp$3 = rest$6.start;
                _tmp$4 = rest$6.end;
                _tmp$5 = true;
                _tmp$6 = false;
                continue;
              }
              _tmp$2 = rest$5.str;
              _tmp$3 = rest$5.start;
              _tmp$4 = rest$5.end;
              _tmp$5 = true;
              _tmp$6 = false;
              continue;
            }
            return false;
          }
          _tmp$2 = rest$4.str;
          _tmp$3 = rest$4.start;
          _tmp$4 = rest$4.end;
          _tmp$5 = false;
          _tmp$6 = false;
          continue;
        }
        return false;
      }
      _tmp$2 = rest$3.str;
      _tmp$3 = rest$3.start;
      _tmp$4 = rest$3.end;
      _tmp$5 = false;
      _tmp$6 = false;
      continue;
    }
  } else {
    return true;
  }
}
function _M0FPC28internal7strconv14eisel__umul128(a, b) {
  const a_lo = BigInt.asUintN(64, a & 4294967295n);
  const a_hi = BigInt.asUintN(64, BigInt.asUintN(64, a) >> BigInt(32 & 63));
  const b_lo = BigInt.asUintN(64, b & 4294967295n);
  const b_hi = BigInt.asUintN(64, BigInt.asUintN(64, b) >> BigInt(32 & 63));
  const x = BigInt.asUintN(64, a_lo * b_lo);
  const y = BigInt.asUintN(64, BigInt.asUintN(64, a_hi * b_lo) + BigInt.asUintN(64, BigInt.asUintN(64, x) >> BigInt(32 & 63)));
  const z = BigInt.asUintN(64, BigInt.asUintN(64, a_lo * b_hi) + BigInt.asUintN(64, y & 4294967295n));
  const hi = BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, a_hi * b_hi) + BigInt.asUintN(64, BigInt.asUintN(64, y) >> BigInt(32 & 63))) + BigInt.asUintN(64, BigInt.asUintN(64, z) >> BigInt(32 & 63)));
  return new _M0TPC28internal7strconv12EiselProduct(BigInt.asUintN(64, a * b), hi);
}
function _M0FPC28internal7strconv20try__eisel__lemire64(mantissa, exponent, negative) {
  if (BigInt.asUintN(64, mantissa) === BigInt.asUintN(64, 0n)) {
    return negative ? $i64_reinterpret_f64(9223372036854775808n) : 0;
  }
  if (BigInt.asIntN(64, exponent) < BigInt.asIntN(64, 18446744073709551268n) || BigInt.asIntN(64, exponent) > BigInt.asIntN(64, 347n)) {
    return _M0FPC16double14not__a__number;
  }
  const exponent$2 = Number(BigInt.asIntN(32, exponent)) | 0;
  const table_index = Math.imul(exponent$2 - -348 | 0, 2) | 0;
  const pow_hi = table_index >>> 0 < _M0FPC28internal7strconv27eisel__lemire__pow10__table.length ? _M0FPC28internal7strconv27eisel__lemire__pow10__table[table_index] : $oob();
  const _p$2 = table_index + 1 | 0;
  const pow_lo = _p$2 >>> 0 < _M0FPC28internal7strconv27eisel__lemire__pow10__table.length ? _M0FPC28internal7strconv27eisel__lemire__pow10__table[_p$2] : $oob();
  const pow_exp2 = 1 + (Math.imul(exponent$2, 108853) >> 15) | 0;
  const leading_zeros = $i64_clz(mantissa);
  const normalized = BigInt.asUintN(64, mantissa << BigInt(leading_zeros & 63));
  let result_exp2 = ((pow_exp2 + 63 | 0) + 1023 | 0) - leading_zeros | 0;
  const product = _M0FPC28internal7strconv14eisel__umul128(normalized, pow_hi);
  let product_hi = product.hi;
  let product_lo = product.lo;
  if (BigInt.asUintN(64, BigInt.asUintN(64, product_hi & 511n)) === BigInt.asUintN(64, 511n) && BigInt.asUintN(64, BigInt.asUintN(64, product_lo + normalized)) < BigInt.asUintN(64, normalized)) {
    const wider = _M0FPC28internal7strconv14eisel__umul128(normalized, pow_lo);
    let merged_hi = product_hi;
    const merged_lo = BigInt.asUintN(64, product_lo + wider.hi);
    if (BigInt.asUintN(64, merged_lo) < BigInt.asUintN(64, product_lo)) {
      merged_hi = BigInt.asUintN(64, merged_hi + 1n);
    }
    if (BigInt.asUintN(64, BigInt.asUintN(64, merged_hi & 511n)) === BigInt.asUintN(64, 511n) && (BigInt.asUintN(64, BigInt.asUintN(64, merged_lo + 1n)) === BigInt.asUintN(64, 0n) && BigInt.asUintN(64, BigInt.asUintN(64, wider.lo + normalized)) < BigInt.asUintN(64, normalized))) {
      return _M0FPC16double14not__a__number;
    }
    product_hi = merged_hi;
    product_lo = merged_lo;
  }
  const top_bit = Number(BigInt.asIntN(32, BigInt.asUintN(64, BigInt.asUintN(64, product_hi) >> BigInt(63 & 63)))) | 0;
  let result_mantissa = BigInt.asUintN(64, BigInt.asUintN(64, product_hi) >> BigInt(top_bit + 9 & 63));
  result_exp2 = result_exp2 - (1 - top_bit | 0) | 0;
  if (BigInt.asUintN(64, product_lo) === BigInt.asUintN(64, 0n) && (BigInt.asUintN(64, BigInt.asUintN(64, product_hi & 511n)) === BigInt.asUintN(64, 0n) && BigInt.asUintN(64, BigInt.asUintN(64, result_mantissa & 3n)) === BigInt.asUintN(64, 1n))) {
    return _M0FPC16double14not__a__number;
  }
  result_mantissa = BigInt.asUintN(64, result_mantissa + BigInt.asUintN(64, result_mantissa & 1n));
  result_mantissa = BigInt.asUintN(64, BigInt.asUintN(64, result_mantissa) >> BigInt(1 & 63));
  if (BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, result_mantissa) >> BigInt(53 & 63))) > BigInt.asUintN(64, 0n)) {
    result_mantissa = BigInt.asUintN(64, BigInt.asUintN(64, result_mantissa) >> BigInt(1 & 63));
    result_exp2 = result_exp2 + 1 | 0;
  }
  if (result_exp2 <= 0 || result_exp2 >= 2047) {
    return _M0FPC16double14not__a__number;
  }
  const exponent_bits = BigInt.asUintN(64, BigInt.asUintN(64, BigInt(result_exp2 >>> 0)) << BigInt(52 & 63));
  let result_bits = BigInt.asUintN(64, exponent_bits | BigInt.asUintN(64, result_mantissa & 4503599627370495n));
  if (negative) {
    result_bits = BigInt.asUintN(64, result_bits | 9223372036854775808n);
  }
  return $i64_reinterpret_f64(result_bits);
}
function _M0MPC28internal7strconv7Decimal9new__priv() {
  return new _M0TPC28internal7strconv7Decimal($makebytes(800, 0), 0, 0, false, false, 0);
}
function _M0MPC28internal7strconv7Decimal4trim(self) {
  while (true) {
    let _tmp$2;
    if (self.digits_num > 0) {
      const _tmp$3 = self.digits;
      const _tmp$4 = self.digits_num - 1 | 0;
      _tmp$2 = (_tmp$4 >>> 0 < _tmp$3.length ? _tmp$3[_tmp$4] : $oob()) === 0;
    } else {
      _tmp$2 = false;
    }
    if (_tmp$2) {
      self.digits_num = self.digits_num - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (self.digits_num === 0) {
    self.decimal_point = 0;
    return;
  } else {
    return;
  }
}
function _M0FPC28internal7strconv26parse__decimal__from__view(str) {
  const d = _M0MPC28internal7strconv7Decimal9new__priv();
  let has_dp = false;
  let has_digits = false;
  let rest;
  _L: {
    _L$2: {
      if ((str.end - str.start | 0) >= 1) {
        const _x = str.str.charCodeAt(str.start);
        switch (_x) {
          case 45: {
            const _x$2 = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
            d.negative = true;
            rest = _x$2;
            break;
          }
          case 43: {
            rest = new _M0TPC16string10StringView(str.str, str.start + 1 | 0, str.end);
            break;
          }
          default: {
            break _L$2;
          }
        }
      } else {
        break _L$2;
      }
      break _L;
    }
    rest = str;
  }
  let rest$2;
  let _tmp$2 = rest;
  while (true) {
    const rest$3 = _tmp$2;
    let rest$4;
    _L$2: {
      _L$3: {
        if ((rest$3.end - rest$3.start | 0) >= 1) {
          const _x = rest$3.str.charCodeAt(rest$3.start);
          if (_x === 95) {
            const _x$2 = new _M0TPC16string10StringView(rest$3.str, rest$3.start + 1 | 0, rest$3.end);
            _tmp$2 = _x$2;
            continue;
          } else {
            if (_x === 46) {
              const _x$2 = new _M0TPC16string10StringView(rest$3.str, rest$3.start + 1 | 0, rest$3.end);
              if (!has_dp) {
                has_dp = true;
                d.decimal_point = d.digits_num;
                _tmp$2 = _x$2;
                continue;
              } else {
                const _bind = _M0FPC28internal7strconv11syntax__errGuE();
                if (_bind.$tag === 1) {
                  const _ok = _bind;
                  _ok._0;
                } else {
                  return _bind;
                }
              }
            } else {
              if (_x >= 48 && _x <= 57) {
                const _x$2 = new _M0TPC16string10StringView(rest$3.str, rest$3.start + 1 | 0, rest$3.end);
                has_digits = true;
                if (_x === 48 && d.digits_num === 0) {
                  d.decimal_point = d.decimal_point - 1 | 0;
                  _tmp$2 = _x$2;
                  continue;
                }
                if (d.digits_num < d.digits.length) {
                  const _tmp$3 = d.digits;
                  const _tmp$4 = d.digits_num;
                  if (_tmp$4 >>> 0 < _tmp$3.length) {
                    _tmp$3[_tmp$4] = (_x - 48 | 0) & 255;
                  } else {
                    $oob();
                  }
                  d.digits_num = d.digits_num + 1 | 0;
                } else {
                  if (!has_dp) {
                    d.overflowed = d.overflowed + 1 | 0;
                  }
                  if (_x !== 48) {
                    d.truncated = true;
                  }
                }
                _tmp$2 = _x$2;
                continue;
              } else {
                rest$4 = rest$3;
                break _L$3;
              }
            }
          }
        } else {
          rest$4 = rest$3;
          break _L$3;
        }
        break _L$2;
      }
      rest$2 = rest$4;
      break;
    }
    continue;
  }
  if (has_digits) {
    if (!has_dp) {
      d.decimal_point = d.digits_num;
    }
    let rest$3;
    let rest$4;
    _L$2: {
      _L$3: {
        if ((rest$2.end - rest$2.start | 0) >= 1) {
          const _x = rest$2.str.charCodeAt(rest$2.start);
          switch (_x) {
            case 101: {
              const _x$2 = new _M0TPC16string10StringView(rest$2.str, rest$2.start + 1 | 0, rest$2.end);
              rest$4 = _x$2;
              break _L$3;
            }
            case 69: {
              const _x$3 = new _M0TPC16string10StringView(rest$2.str, rest$2.start + 1 | 0, rest$2.end);
              rest$4 = _x$3;
              break _L$3;
            }
            default: {
              rest$3 = rest$2;
            }
          }
        } else {
          rest$3 = rest$2;
        }
        break _L$2;
      }
      let exp_sign = 1;
      let rest$5;
      if ((rest$4.end - rest$4.start | 0) >= 1) {
        const _x = rest$4.str.charCodeAt(rest$4.start);
        switch (_x) {
          case 43: {
            rest$5 = new _M0TPC16string10StringView(rest$4.str, rest$4.start + 1 | 0, rest$4.end);
            break;
          }
          case 45: {
            const _x$2 = new _M0TPC16string10StringView(rest$4.str, rest$4.start + 1 | 0, rest$4.end);
            exp_sign = -1;
            rest$5 = _x$2;
            break;
          }
          default: {
            rest$5 = rest$4;
          }
        }
      } else {
        rest$5 = rest$4;
      }
      _L$4: {
        _L$5: {
          if ((rest$5.end - rest$5.start | 0) >= 1) {
            const _x = rest$5.str.charCodeAt(rest$5.start);
            if (_x >= 48 && _x <= 57) {
              const effective_dp = d.decimal_point + d.overflowed | 0;
              const exp_limit = exp_sign > 0 ? (effective_dp < 311 ? 311 - effective_dp | 0 : 0) : effective_dp > -331 ? effective_dp + 331 | 0 : 0;
              let exp = 0;
              let rest$6;
              let _tmp$3 = rest$5;
              while (true) {
                const rest$7 = _tmp$3;
                let rest$8;
                _L$6: {
                  if ((rest$7.end - rest$7.start | 0) >= 1) {
                    const _x$2 = rest$7.str.charCodeAt(rest$7.start);
                    if (_x$2 === 95) {
                      const _x$3 = new _M0TPC16string10StringView(rest$7.str, rest$7.start + 1 | 0, rest$7.end);
                      _tmp$3 = _x$3;
                      continue;
                    } else {
                      if (_x$2 >= 48 && _x$2 <= 57) {
                        const _x$3 = new _M0TPC16string10StringView(rest$7.str, rest$7.start + 1 | 0, rest$7.end);
                        if (exp < exp_limit) {
                          exp = (Math.imul(exp, 10) | 0) + (_x$2 - 48 | 0) | 0;
                          if (exp > exp_limit) {
                            exp = exp_limit;
                          }
                        }
                        _tmp$3 = _x$3;
                        continue;
                      } else {
                        rest$8 = rest$7;
                        break _L$6;
                      }
                    }
                  } else {
                    rest$8 = rest$7;
                    break _L$6;
                  }
                }
                rest$6 = rest$8;
                break;
              }
              d.decimal_point = d.decimal_point + (Math.imul(exp_sign, exp) | 0) | 0;
              rest$3 = rest$6;
            } else {
              break _L$5;
            }
          } else {
            break _L$5;
          }
          break _L$4;
        }
        const _bind = _M0FPC28internal7strconv11syntax__errGlE();
        if (_bind.$tag === 1) {
          const _ok = _bind;
          rest$3 = _ok._0;
        } else {
          return _bind;
        }
      }
    }
    if ((rest$3.end - rest$3.start | 0) === 0) {
      _M0MPC28internal7strconv7Decimal4trim(d);
      return new _M0DTPC16result6ResultGRPC28internal7strconv7DecimalRPC15error5ErrorE2Ok(d);
    } else {
      return _M0FPC28internal7strconv11syntax__errGlE();
    }
  } else {
    return _M0FPC28internal7strconv11syntax__errGlE();
  }
}
function _M0FPC28internal7strconv20parse__decimal__priv(str) {
  return _M0FPC28internal7strconv26parse__decimal__from__view(str);
}
function _M0FPC28internal7strconv14assemble__bits(mantissa, exponent, negative) {
  const biased_exp = exponent - _M0FPC28internal7strconv12double__info.bias | 0;
  let bits = BigInt.asUintN(64, mantissa & BigInt.asUintN(64, BigInt.asUintN(64, 1n << BigInt(_M0FPC28internal7strconv12double__info.mantissa_bits & 63)) - 1n));
  const exp_bits = BigInt.asUintN(64, BigInt(biased_exp & ((1 << _M0FPC28internal7strconv12double__info.exponent_bits) - 1 | 0)));
  bits = BigInt.asUintN(64, bits | BigInt.asUintN(64, exp_bits << BigInt(_M0FPC28internal7strconv12double__info.mantissa_bits & 63)));
  if (negative) {
    bits = BigInt.asUintN(64, bits | BigInt.asUintN(64, BigInt.asUintN(64, 1n << BigInt(_M0FPC28internal7strconv12double__info.mantissa_bits & 63)) << BigInt(_M0FPC28internal7strconv12double__info.exponent_bits & 63)));
  }
  return bits;
}
function _M0MPC28internal7strconv7Decimal17should__round__up(self, d) {
  if (d < 0 || d >= self.digits_num) {
    return false;
  }
  let _tmp$2;
  const _tmp$3 = self.digits;
  if ((d >>> 0 < _tmp$3.length ? _tmp$3[d] : $oob()) === 5) {
    _tmp$2 = (d + 1 | 0) === self.digits_num;
  } else {
    _tmp$2 = false;
  }
  if (_tmp$2) {
    if (self.truncated) {
      return true;
    }
    let _tmp$4;
    if (d > 0) {
      const _tmp$5 = self.digits;
      const _tmp$6 = d - 1 | 0;
      _tmp$4 = ((_tmp$6 >>> 0 < _tmp$5.length ? _tmp$5[_tmp$6] : $oob()) % 2 | 0) !== 0;
    } else {
      _tmp$4 = false;
    }
    return _tmp$4;
  }
  const _tmp$4 = self.digits;
  return (d >>> 0 < _tmp$4.length ? _tmp$4[d] : $oob()) >= 5;
}
function _M0MPC28internal7strconv7Decimal16rounded__integer(self) {
  if (self.decimal_point > 20) {
    return 18446744073709551615n;
  }
  let _tmp$2 = 0n;
  let _tmp$3 = 0;
  while (true) {
    const n = _tmp$2;
    const i = _tmp$3;
    if (i < self.decimal_point && i < self.digits_num) {
      const _tmp$4 = BigInt.asUintN(64, n * 10n);
      const _tmp$5 = self.digits;
      const _p$2 = i >>> 0 < _tmp$5.length ? _tmp$5[i] : $oob();
      _tmp$2 = BigInt.asUintN(64, _tmp$4 + BigInt.asUintN(64, BigInt(_p$2)));
      _tmp$3 = i + 1 | 0;
      continue;
    } else {
      let n$2;
      let _tmp$4 = n;
      let _tmp$5 = i;
      while (true) {
        const n$3 = _tmp$4;
        const i$2 = _tmp$5;
        if (i$2 < self.decimal_point) {
          _tmp$4 = BigInt.asUintN(64, n$3 * 10n);
          _tmp$5 = i$2 + 1 | 0;
          continue;
        } else {
          n$2 = n$3;
          break;
        }
      }
      return _M0MPC28internal7strconv7Decimal17should__round__up(self, self.decimal_point) ? BigInt.asUintN(64, n$2 + 1n) : n$2;
    }
  }
}
function _M0MPC28internal7strconv7Decimal11new__digits(self, s) {
  const new_digits = (s >>> 0 < _M0FPC28internal7strconv19left__shift__cheats.length ? _M0FPC28internal7strconv19left__shift__cheats[s] : $oob())._0;
  const cheat_num = (s >>> 0 < _M0FPC28internal7strconv19left__shift__cheats.length ? _M0FPC28internal7strconv19left__shift__cheats[s] : $oob())._1;
  const _bind = cheat_num.length;
  let less;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < _bind) {
      const code_unit = cheat_num.charCodeAt(i);
      if (i >= self.digits_num) {
        less = true;
        break;
      }
      const d = code_unit - 48 | 0;
      const _tmp$3 = self.digits;
      if ((i >>> 0 < _tmp$3.length ? _tmp$3[i] : $oob()) !== d) {
        const _tmp$4 = self.digits;
        less = (i >>> 0 < _tmp$4.length ? _tmp$4[i] : $oob()) < d;
        break;
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      less = false;
      break;
    }
  }
  return less ? new_digits - 1 | 0 : new_digits;
}
function _M0MPC28internal7strconv7Decimal11left__shift(self, s) {
  const new_digits = _M0MPC28internal7strconv7Decimal11new__digits(self, s);
  let read_index = self.digits_num - 1 | 0;
  let write_index = self.digits_num + new_digits | 0;
  let acc = 0n;
  while (true) {
    if (read_index >= 0) {
      const _tmp$2 = self.digits;
      const _tmp$3 = read_index;
      const _p$2 = _tmp$3 >>> 0 < _tmp$2.length ? _tmp$2[_tmp$3] : $oob();
      const d = BigInt.asUintN(64, BigInt(_p$2));
      acc = BigInt.asUintN(64, acc + BigInt.asUintN(64, d << BigInt(s & 63)));
      if (10n === 0n) {
        $panic();
      }
      const quo = BigInt.asUintN(64, BigInt.asIntN(64, acc) / BigInt.asIntN(64, 10n));
      const rem = Number(BigInt.asIntN(32, BigInt.asUintN(64, acc - BigInt.asUintN(64, quo * 10n)))) | 0;
      write_index = write_index - 1 | 0;
      if (write_index < self.digits.length) {
        const _tmp$4 = self.digits;
        const _tmp$5 = write_index;
        if (_tmp$5 >>> 0 < _tmp$4.length) {
          _tmp$4[_tmp$5] = rem & 255;
        } else {
          $oob();
        }
      } else {
        if (rem !== 0) {
          self.truncated = true;
        }
      }
      acc = quo;
      read_index = read_index - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  while (true) {
    if (BigInt.asIntN(64, acc) > BigInt.asIntN(64, 0n)) {
      if (10n === 0n) {
        $panic();
      }
      const quo = BigInt.asUintN(64, BigInt.asIntN(64, acc) / BigInt.asIntN(64, 10n));
      const rem = Number(BigInt.asIntN(32, BigInt.asUintN(64, acc - BigInt.asUintN(64, 10n * quo)))) | 0;
      write_index = write_index - 1 | 0;
      if (write_index < self.digits.length) {
        const _tmp$2 = self.digits;
        const _tmp$3 = write_index;
        if (_tmp$3 >>> 0 < _tmp$2.length) {
          _tmp$2[_tmp$3] = rem & 255;
        } else {
          $oob();
        }
      } else {
        if (rem !== 0) {
          self.truncated = true;
        }
      }
      acc = quo;
      continue;
    } else {
      break;
    }
  }
  self.digits_num = self.digits_num + new_digits | 0;
  if (self.digits_num > self.digits.length) {
    self.digits_num = self.digits.length;
  }
  self.decimal_point = self.decimal_point + new_digits | 0;
  _M0MPC28internal7strconv7Decimal4trim(self);
}
function _M0MPC28internal7strconv7Decimal12right__shift(self, s) {
  let read_index = 0;
  let write_index = 0;
  let acc = 0n;
  while (true) {
    if (BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, acc) >> BigInt(s & 63))) === BigInt.asUintN(64, 0n)) {
      if (read_index >= self.digits_num) {
        while (true) {
          if (BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, acc) >> BigInt(s & 63))) === BigInt.asUintN(64, 0n)) {
            acc = BigInt.asUintN(64, acc * 10n);
            read_index = read_index + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        break;
      }
      const _tmp$2 = self.digits;
      const _tmp$3 = read_index;
      const d = _tmp$3 >>> 0 < _tmp$2.length ? _tmp$2[_tmp$3] : $oob();
      acc = BigInt.asUintN(64, BigInt.asUintN(64, acc * 10n) + BigInt.asUintN(64, BigInt(d)));
      read_index = read_index + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  self.decimal_point = self.decimal_point - (read_index - 1 | 0) | 0;
  const mask = BigInt.asUintN(64, BigInt.asUintN(64, 1n << BigInt(s & 63)) - 1n);
  while (true) {
    if (read_index < self.digits_num) {
      const out = BigInt.asUintN(64, BigInt.asUintN(64, acc) >> BigInt(s & 63));
      const _tmp$2 = self.digits;
      const _tmp$3 = write_index;
      if (_tmp$3 >>> 0 < _tmp$2.length) {
        _tmp$2[_tmp$3] = (Number(BigInt.asIntN(32, out)) | 0) & 255;
      } else {
        $oob();
      }
      write_index = write_index + 1 | 0;
      acc = BigInt.asUintN(64, acc & mask);
      const _tmp$4 = self.digits;
      const _tmp$5 = read_index;
      const d = _tmp$5 >>> 0 < _tmp$4.length ? _tmp$4[_tmp$5] : $oob();
      acc = BigInt.asUintN(64, BigInt.asUintN(64, acc * 10n) + BigInt.asUintN(64, BigInt(d)));
      read_index = read_index + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  while (true) {
    if (BigInt.asUintN(64, acc) > BigInt.asUintN(64, 0n)) {
      const out = BigInt.asUintN(64, BigInt.asUintN(64, acc) >> BigInt(s & 63));
      if (write_index < self.digits.length) {
        const _tmp$2 = self.digits;
        const _tmp$3 = write_index;
        if (_tmp$3 >>> 0 < _tmp$2.length) {
          _tmp$2[_tmp$3] = (Number(BigInt.asIntN(32, out)) | 0) & 255;
        } else {
          $oob();
        }
        write_index = write_index + 1 | 0;
      } else {
        if (BigInt.asUintN(64, out) > BigInt.asUintN(64, 0n)) {
          self.truncated = true;
        }
      }
      acc = BigInt.asUintN(64, acc & mask);
      acc = BigInt.asUintN(64, acc * 10n);
      continue;
    } else {
      break;
    }
  }
  self.digits_num = write_index;
  _M0MPC28internal7strconv7Decimal4trim(self);
}
function _M0MPC28internal7strconv7Decimal11shift__priv(self, s) {
  if (self.digits_num === 0) {
    return undefined;
  }
  let s$2 = s;
  if (s$2 > 0) {
    while (true) {
      if (s$2 > 59) {
        _M0MPC28internal7strconv7Decimal11left__shift(self, 59);
        s$2 = s$2 - 59 | 0;
        continue;
      } else {
        break;
      }
    }
    _M0MPC28internal7strconv7Decimal11left__shift(self, s$2);
  }
  if (s$2 < 0) {
    while (true) {
      if (s$2 < -59) {
        _M0MPC28internal7strconv7Decimal12right__shift(self, 59);
        s$2 = s$2 + 59 | 0;
        continue;
      } else {
        break;
      }
    }
    _M0MPC28internal7strconv7Decimal12right__shift(self, -s$2 | 0);
    return;
  } else {
    return;
  }
}
function _M0MPC28internal7strconv7Decimal16to__double__priv(self) {
  let exponent = 0;
  let mantissa = 0n;
  const effective_dp = self.decimal_point + self.overflowed | 0;
  if (self.digits_num === 0 || effective_dp < -330) {
    mantissa = 0n;
    exponent = _M0FPC28internal7strconv12double__info.bias;
    const bits = _M0FPC28internal7strconv14assemble__bits(mantissa, exponent, self.negative);
    return new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok($i64_reinterpret_f64(bits));
  }
  if (self.decimal_point > 310) {
    const _bind = _M0FPC28internal7strconv10range__errGuE();
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
  }
  self.decimal_point = self.decimal_point + self.overflowed | 0;
  while (true) {
    if (self.decimal_point > 0) {
      let n;
      if (self.decimal_point >= _M0FPC28internal7strconv6powtab.length) {
        n = 60;
      } else {
        const _p$2 = self.decimal_point;
        n = _p$2 >>> 0 < _M0FPC28internal7strconv6powtab.length ? _M0FPC28internal7strconv6powtab[_p$2] : $oob();
      }
      _M0MPC28internal7strconv7Decimal11shift__priv(self, -n | 0);
      exponent = exponent + n | 0;
      continue;
    } else {
      break;
    }
  }
  while (true) {
    let _tmp$2;
    if (self.decimal_point < 0) {
      _tmp$2 = true;
    } else {
      let _tmp$3;
      if (self.decimal_point === 0) {
        const _tmp$4 = self.digits;
        _tmp$3 = (0 >>> 0 < _tmp$4.length ? _tmp$4[0] : $oob()) < 5;
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    }
    if (_tmp$2) {
      let n;
      if ((-self.decimal_point | 0) >= _M0FPC28internal7strconv6powtab.length) {
        n = 60;
      } else {
        const _p$2 = -self.decimal_point | 0;
        n = _p$2 >>> 0 < _M0FPC28internal7strconv6powtab.length ? _M0FPC28internal7strconv6powtab[_p$2] : $oob();
      }
      _M0MPC28internal7strconv7Decimal11shift__priv(self, n);
      exponent = exponent - n | 0;
      continue;
    } else {
      break;
    }
  }
  exponent = exponent - 1 | 0;
  if (exponent < (_M0FPC28internal7strconv12double__info.bias + 1 | 0)) {
    const n = (_M0FPC28internal7strconv12double__info.bias + 1 | 0) - exponent | 0;
    _M0MPC28internal7strconv7Decimal11shift__priv(self, -n | 0);
    exponent = exponent + n | 0;
  }
  if ((exponent - _M0FPC28internal7strconv12double__info.bias | 0) >= ((1 << _M0FPC28internal7strconv12double__info.exponent_bits) - 1 | 0)) {
    const _bind = _M0FPC28internal7strconv10range__errGuE();
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      return _bind;
    }
  }
  _M0MPC28internal7strconv7Decimal11shift__priv(self, _M0FPC28internal7strconv12double__info.mantissa_bits + 1 | 0);
  mantissa = _M0MPC28internal7strconv7Decimal16rounded__integer(self);
  if (BigInt.asUintN(64, mantissa) === BigInt.asUintN(64, BigInt.asUintN(64, 2n << BigInt(_M0FPC28internal7strconv12double__info.mantissa_bits & 63)))) {
    mantissa = BigInt.asUintN(64, BigInt.asIntN(64, mantissa) >> BigInt(1 & 63));
    exponent = exponent + 1 | 0;
    if ((exponent - _M0FPC28internal7strconv12double__info.bias | 0) >= ((1 << _M0FPC28internal7strconv12double__info.exponent_bits) - 1 | 0)) {
      const _bind = _M0FPC28internal7strconv10range__errGuE();
      if (_bind.$tag === 1) {
        const _ok = _bind;
        _ok._0;
      } else {
        return _bind;
      }
    }
  }
  if (BigInt.asUintN(64, BigInt.asUintN(64, mantissa & BigInt.asUintN(64, 1n << BigInt(_M0FPC28internal7strconv12double__info.mantissa_bits & 63)))) === BigInt.asUintN(64, 0n)) {
    exponent = _M0FPC28internal7strconv12double__info.bias;
  }
  const bits = _M0FPC28internal7strconv14assemble__bits(mantissa, exponent, self.negative);
  return new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok($i64_reinterpret_f64(bits));
}
function _M0FPC28internal7strconv17pow10__fast__path(exponent) {
  const _p$2 = exponent & 31;
  return _p$2 >>> 0 < _M0FPC28internal7strconv5table.length ? _M0FPC28internal7strconv5table[_p$2] : $oob();
}
function _M0MPC28internal7strconv6Number14is__fast__path(self) {
  return BigInt.asIntN(64, _M0FPC28internal7strconv25min__exponent__fast__path) <= BigInt.asIntN(64, self.exponent) && (BigInt.asIntN(64, self.exponent) <= BigInt.asIntN(64, _M0FPC28internal7strconv36max__exponent__disguised__fast__path) && (BigInt.asUintN(64, self.mantissa) <= BigInt.asUintN(64, _M0FPC28internal7strconv25max__mantissa__fast__path) && !self.many_digits));
}
function _M0MPC28internal7strconv6Number15try__fast__path(self) {
  if (_M0MPC28internal7strconv6Number14is__fast__path(self)) {
    let value;
    if (BigInt.asIntN(64, self.exponent) <= BigInt.asIntN(64, _M0FPC28internal7strconv25max__exponent__fast__path)) {
      const value$2 = $f64_convert_i64_u(BigInt.asUintN(64, self.mantissa));
      value = BigInt.asIntN(64, self.exponent) < BigInt.asIntN(64, 0n) ? value$2 / _M0FPC28internal7strconv17pow10__fast__path(-(Number(BigInt.asIntN(32, self.exponent)) | 0) | 0) : value$2 * _M0FPC28internal7strconv17pow10__fast__path(Number(BigInt.asIntN(32, self.exponent)) | 0);
    } else {
      const shift = BigInt.asUintN(64, self.exponent - _M0FPC28internal7strconv25max__exponent__fast__path);
      const _tmp$2 = self.mantissa;
      const _p$2 = Number(BigInt.asIntN(32, shift)) | 0;
      const _bind = _M0FPC28internal7strconv12checked__mul(_tmp$2, _p$2 >>> 0 < _M0FPC28internal7strconv10int__pow10.length ? _M0FPC28internal7strconv10int__pow10[_p$2] : $oob());
      if (_bind === undefined) {
        return _M0DTPC16option6OptionGdE4None__;
      } else {
        const _Some = _bind;
        const _mantissa = _Some;
        if (BigInt.asUintN(64, _mantissa) > BigInt.asUintN(64, _M0FPC28internal7strconv25max__mantissa__fast__path)) {
          return _M0DTPC16option6OptionGdE4None__;
        }
        value = $f64_convert_i64_u(BigInt.asUintN(64, _mantissa)) * _M0FPC28internal7strconv17pow10__fast__path(Number(BigInt.asIntN(32, _M0FPC28internal7strconv25max__exponent__fast__path)) | 0);
      }
    }
    return new _M0DTPC16option6OptionGdE4Some(self.negative ? -value : value);
  } else {
    return _M0DTPC16option6OptionGdE4None__;
  }
}
function _M0FPC28internal7strconv13parse__double(str) {
  if (!((str.end - str.start | 0) === 0)) {
    if (_M0FPC28internal7strconv17check__underscore(str)) {
      const _bind = _M0FPC28internal7strconv13parse__number(str);
      let _bind$2;
      if (_bind.$tag === 1) {
        const _ok = _bind;
        _bind$2 = _ok._0;
      } else {
        return _bind;
      }
      if (_bind$2 === undefined) {
        return _M0FPC28internal7strconv15parse__inf__nan(str);
      } else {
        const _Some = _bind$2;
        const _num = _Some;
        const _bind$3 = _M0MPC28internal7strconv6Number15try__fast__path(_num);
        if (_bind$3.$tag === 1) {
          const _Some$2 = _bind$3;
          const _value = _Some$2._0;
          return new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(_value);
        } else {
          const fast = _num.many_digits ? _M0FPC16double14not__a__number : _M0FPC28internal7strconv20try__eisel__lemire64(_num.mantissa, _num.exponent, _num.negative);
          if (fast !== fast) {
            const _bind$4 = _M0FPC28internal7strconv20parse__decimal__priv(str);
            let _tmp$2;
            if (_bind$4.$tag === 1) {
              const _ok = _bind$4;
              _tmp$2 = _ok._0;
            } else {
              return _bind$4;
            }
            return _M0MPC28internal7strconv7Decimal16to__double__priv(_tmp$2);
          } else {
            return new _M0DTPC16result6ResultGdRPC15error5ErrorE2Ok(fast);
          }
        }
      }
    } else {
      return _M0FPC28internal7strconv11syntax__errGdE();
    }
  } else {
    return _M0FPC28internal7strconv11syntax__errGdE();
  }
}
function _M0MPC14json4Json4JsonGdE(value) {
  return _M0IPC16double6DoublePC14json6ToJson8to__json(value);
}
function _M0FPC14json20offset__to__position(input, offset) {
  const _bind = _M0MPC16string10StringView11code__units(input);
  const _bind$2 = _bind.end - _bind.start | 0;
  const _bind$3 = offset < 0 ? 0 : offset > _bind$2 ? _bind$2 : offset;
  const _bind_buf = _bind.buf;
  const _bind_start = _bind.start;
  const _bind_end = _bind$3 + _bind.start | 0;
  const _bind$4 = _bind_end - _bind_start | 0;
  let _tmp$2 = 0;
  let _tmp$3 = 1;
  let _tmp$4 = 0;
  while (true) {
    const _ = _tmp$2;
    const line = _tmp$3;
    const column = _tmp$4;
    if (_ < _bind$4) {
      const code_unit = _bind_buf[_bind_start + _ | 0];
      if (code_unit === 10) {
        _tmp$2 = _ + 1 | 0;
        _tmp$3 = line + 1 | 0;
        _tmp$4 = 0;
        continue;
      } else {
        _tmp$2 = _ + 1 | 0;
        _tmp$4 = column + 1 | 0;
        continue;
      }
    } else {
      return new _M0TPC14json8Position(line, column);
    }
  }
}
function _M0MPC14json12ParseContext21invalid__char_2einnerGORPC14json4JsonE(ctx, shift) {
  const offset = ctx.offset + shift | 0;
  return new _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE3Err(new _M0DTPC15error5Error52moonbitlang_2fcore_2fjson_2eParseError_2eInvalidChar(_M0FPC14json20offset__to__position(ctx.input, offset), _M0MPC16option6Option10unwrap__orGcE(_M0MPC16string10StringView9get__char(ctx.input, offset), 65533)));
}
function _M0MPC14json12ParseContext21invalid__char_2einnerGcE(ctx, shift) {
  const offset = ctx.offset + shift | 0;
  return new _M0DTPC16result6ResultGcRPC14json10ParseErrorE3Err(new _M0DTPC15error5Error52moonbitlang_2fcore_2fjson_2eParseError_2eInvalidChar(_M0FPC14json20offset__to__position(ctx.input, offset), _M0MPC16option6Option10unwrap__orGcE(_M0MPC16string10StringView9get__char(ctx.input, offset), 65533)));
}
function _M0MPC14json12ParseContext21invalid__char_2einnerGiE(ctx, shift) {
  const offset = ctx.offset + shift | 0;
  return new _M0DTPC16result6ResultGiRPC14json10ParseErrorE3Err(new _M0DTPC15error5Error52moonbitlang_2fcore_2fjson_2eParseError_2eInvalidChar(_M0FPC14json20offset__to__position(ctx.input, offset), _M0MPC16option6Option10unwrap__orGcE(_M0MPC16string10StringView9get__char(ctx.input, offset), 65533)));
}
function _M0MPC14json12ParseContext21invalid__char_2einnerGsE(ctx, shift) {
  const offset = ctx.offset + shift | 0;
  return new _M0DTPC16result6ResultGsRPC14json10ParseErrorE3Err(new _M0DTPC15error5Error52moonbitlang_2fcore_2fjson_2eParseError_2eInvalidChar(_M0FPC14json20offset__to__position(ctx.input, offset), _M0MPC16option6Option10unwrap__orGcE(_M0MPC16string10StringView9get__char(ctx.input, offset), 65533)));
}
function _M0MPC14json12ParseContext21invalid__char_2einnerGuE(ctx, shift) {
  const offset = ctx.offset + shift | 0;
  return new _M0DTPC16result6ResultGuRPC14json10ParseErrorE3Err(new _M0DTPC15error5Error52moonbitlang_2fcore_2fjson_2eParseError_2eInvalidChar(_M0FPC14json20offset__to__position(ctx.input, offset), _M0MPC16option6Option10unwrap__orGcE(_M0MPC16string10StringView9get__char(ctx.input, offset), 65533)));
}
function _M0IPC14json10ParseErrorPB4Show6output(self, logger) {
  switch (self.$tag) {
    case 5: {
      const _InvalidChar = self;
      const _x = _InvalidChar._0;
      const _line = _x.line;
      const _column = _x.column;
      const _c = _InvalidChar._1;
      logger.method_table.method_0(logger.self, "Invalid character ");
      logger.method_table.method_4(logger.self, { self: _M0MPC14char4Char14escape_2einner(_c, true), method_table: _M0FP052String_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      logger.method_table.method_0(logger.self, " at line ");
      logger.method_table.method_4(logger.self, { self: _line, method_table: _M0FP049Int_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      logger.method_table.method_0(logger.self, ", column ");
      logger.method_table.method_4(logger.self, { self: _column, method_table: _M0FP049Int_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      return;
    }
    case 4: {
      logger.method_table.method_0(logger.self, "Unexpected end of file");
      return;
    }
    case 1: {
      const _DuplicateKey = self;
      const _x$2 = _DuplicateKey._0;
      const _line$2 = _x$2.line;
      const _column$2 = _x$2.column;
      const _key = _DuplicateKey._1;
      logger.method_table.method_0(logger.self, "Duplicate key ");
      logger.method_table.method_4(logger.self, { self: _M0MPC16string6String14escape_2einner(_key, true), method_table: _M0FP052String_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      logger.method_table.method_0(logger.self, " at line ");
      logger.method_table.method_4(logger.self, { self: _line$2, method_table: _M0FP049Int_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      logger.method_table.method_0(logger.self, ", column ");
      logger.method_table.method_4(logger.self, { self: _column$2, method_table: _M0FP049Int_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      return;
    }
    case 3: {
      const _InvalidNumber = self;
      const _x$3 = _InvalidNumber._0;
      const _line$3 = _x$3.line;
      const _column$3 = _x$3.column;
      const _s = _InvalidNumber._1;
      logger.method_table.method_0(logger.self, "Invalid number ");
      logger.method_table.method_4(logger.self, { self: _s, method_table: _M0FP052String_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      logger.method_table.method_0(logger.self, " at line ");
      logger.method_table.method_4(logger.self, { self: _line$3, method_table: _M0FP049Int_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      logger.method_table.method_0(logger.self, ", column ");
      logger.method_table.method_4(logger.self, { self: _column$3, method_table: _M0FP049Int_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      return;
    }
    case 2: {
      const _InvalidIdentEscape = self;
      const _x$4 = _InvalidIdentEscape._0;
      const _line$4 = _x$4.line;
      const _column$4 = _x$4.column;
      logger.method_table.method_0(logger.self, "Invalid escape sequence in identifier at line ");
      logger.method_table.method_4(logger.self, { self: _line$4, method_table: _M0FP049Int_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      logger.method_table.method_0(logger.self, ", column ");
      logger.method_table.method_4(logger.self, { self: _column$4, method_table: _M0FP049Int_24as_24_40moonbitlang_2fcore_2fbuiltin_2eShow });
      return;
    }
    default: {
      logger.method_table.method_0(logger.self, "Depth limit exceeded, please increase the max_nesting_depth parameter");
      return;
    }
  }
}
function _M0IPC16double6DoublePC14json6ToJson8to__json(self) {
  if (self !== self) {
    const _p$2 = "NaN";
    return new _M0DTPC14json4Json6String(_p$2);
  } else {
    if (self > $i64_reinterpret_f64(9218868437227405311n)) {
      const _p$2 = "Infinity";
      return new _M0DTPC14json4Json6String(_p$2);
    } else {
      if (self < $i64_reinterpret_f64(18442240474082181119n)) {
        const _p$2 = "-Infinity";
        return new _M0DTPC14json4Json6String(_p$2);
      } else {
        const _p$2 = undefined;
        return new _M0DTPC14json4Json6Number(self, _p$2);
      }
    }
  }
}
function _M0MPC14json12ParseContext21lex__skip__whitespace(ctx) {
  const end = ctx.end_offset;
  let _tmp$2;
  let _tmp$3 = ctx.offset;
  _L: while (true) {
    const offset = _tmp$3;
    if (offset >= end) {
      _tmp$2 = offset;
      break;
    }
    _L$2: {
      const _bind = ctx.input;
      const _bind$2 = _bind.str.charCodeAt(_bind.start + offset | 0);
      switch (_bind$2) {
        case 32: {
          break _L$2;
        }
        case 9: {
          break _L$2;
        }
        case 13: {
          break _L$2;
        }
        case 10: {
          break _L$2;
        }
        default: {
          _tmp$2 = offset;
          break _L;
        }
      }
    }
    _tmp$3 = offset + 1 | 0;
    continue;
  }
  ctx.offset = _tmp$2;
}
function _M0FPC14json12checked__mul(a, b) {
  if (BigInt.asUintN(64, a) === BigInt.asUintN(64, 0n) || BigInt.asUintN(64, b) === BigInt.asUintN(64, 0n)) {
    return _M0FPC14json12checked__mulN6constrS1827;
  }
  if (BigInt.asUintN(64, a) === BigInt.asUintN(64, 1n)) {
    return b;
  }
  if (BigInt.asUintN(64, b) === BigInt.asUintN(64, 1n)) {
    return a;
  }
  if ($i64_clz(b) === 0 || $i64_clz(a) === 0) {
    return undefined;
  }
  if (b === 0n) {
    $panic();
  }
  const quotient = BigInt.asUintN(64, BigInt.asUintN(64, 18446744073709551615n) / BigInt.asUintN(64, b));
  return BigInt.asUintN(64, a) > BigInt.asUintN(64, quotient) ? undefined : BigInt.asUintN(64, a * b);
}
function _M0FPC14json23json__pow10__fast__path(exponent) {
  const _p$2 = exponent & 31;
  return _p$2 >>> 0 < _M0FPC14json12pow10__table.length ? _M0FPC14json12pow10__table[_p$2] : $oob();
}
function _M0MPC14json14JsonNumberScan17try__fast__double(self) {
  if (BigInt.asUintN(64, self.mantissa) === BigInt.asUintN(64, 0n)) {
    return self.negative ? -0 : 0;
  }
  if (self.many_digits || (BigInt.asIntN(64, self.exponent) < BigInt.asIntN(64, 18446744073709551594n) || (BigInt.asIntN(64, self.exponent) > BigInt.asIntN(64, 37n) || BigInt.asUintN(64, self.mantissa) > BigInt.asUintN(64, 9007199254740992n)))) {
    return _M0FPC16double14not__a__number;
  }
  let value;
  if (BigInt.asIntN(64, self.exponent) <= BigInt.asIntN(64, 22n)) {
    const value$2 = $f64_convert_i64_u(BigInt.asUintN(64, self.mantissa));
    value = BigInt.asIntN(64, self.exponent) < BigInt.asIntN(64, 0n) ? value$2 / _M0FPC14json23json__pow10__fast__path(-(Number(BigInt.asIntN(32, self.exponent)) | 0) | 0) : value$2 * _M0FPC14json23json__pow10__fast__path(Number(BigInt.asIntN(32, self.exponent)) | 0);
  } else {
    const shift = BigInt.asUintN(64, self.exponent - 22n);
    const _tmp$2 = self.mantissa;
    const _p$2 = Number(BigInt.asIntN(32, shift)) | 0;
    const _bind = _M0FPC14json12checked__mul(_tmp$2, _p$2 >>> 0 < _M0FPC14json17int__pow10__table.length ? _M0FPC14json17int__pow10__table[_p$2] : $oob());
    if (_bind === undefined) {
      return _M0FPC16double14not__a__number;
    } else {
      const _Some = _bind;
      const _mantissa = _Some;
      if (BigInt.asUintN(64, _mantissa) > BigInt.asUintN(64, 9007199254740992n)) {
        return _M0FPC16double14not__a__number;
      }
      value = $f64_convert_i64_u(BigInt.asUintN(64, _mantissa)) * _M0FPC14json23json__pow10__fast__path(22);
    }
  }
  return self.negative ? -value : value;
}
function _M0MPC14json12ParseContext17lex__integer__end(ctx, start, end) {
  const _bind = ctx.input;
  const negative = _bind.str.charCodeAt(_bind.start + start | 0) === 45;
  const number_start = negative ? start + 1 | 0 : start;
  let _tmp$2 = number_start;
  let _tmp$3 = 0n;
  while (true) {
    const i = _tmp$2;
    const acc = _tmp$3;
    if (i >= end) {
      const value = negative ? BigInt.asUintN(64, -acc) : acc;
      const _bind$2 = $f64_convert_i64(BigInt.asIntN(64, value));
      const _bind$3 = undefined;
      return new _M0TPC14json11LexedNumber(_bind$3, _bind$2);
    }
    const _bind$2 = ctx.input;
    const digit = BigInt.asUintN(64, BigInt(_bind$2.str.charCodeAt(_bind$2.start + i | 0) - 48 | 0));
    if (10n === 0n) {
      $panic();
    }
    if (BigInt.asIntN(64, acc) > BigInt.asIntN(64, BigInt.asUintN(64, BigInt.asIntN(64, BigInt.asUintN(64, 9007199254740991n - digit)) / BigInt.asIntN(64, 10n)))) {
      const s = _M0MPC16string10StringView12unsafe__view(ctx.input, start, end);
      let _try_err;
      _L: {
        const _bind$3 = _M0FPC28internal7strconv13parse__double(s);
        let value;
        if (_bind$3.$tag === 1) {
          const _ok = _bind$3;
          value = _ok._0;
        } else {
          const _err = _bind$3;
          _try_err = _err._0;
          break _L;
        }
        const _bind$4 = s;
        return new _M0TPC14json11LexedNumber(_bind$4, value);
      }
      let _tmp$4;
      if (negative) {
        const _bind$3 = s;
        _tmp$4 = new _M0TPC14json11LexedNumber(_bind$3, _M0FPC16double13neg__infinity);
      } else {
        const _bind$3 = s;
        _tmp$4 = new _M0TPC14json11LexedNumber(_bind$3, _M0FPC16double8infinity);
      }
      return _tmp$4;
    }
    _tmp$2 = i + 1 | 0;
    _tmp$3 = BigInt.asUintN(64, BigInt.asUintN(64, acc * 10n) + digit);
    continue;
  }
}
function _M0MPC14json12ParseContext18scan__json__number(ctx, start, end) {
  const _bind = ctx.input;
  const negative = _bind.str.charCodeAt(_bind.start + start | 0) === 45;
  let has_decimal = false;
  let has_exponent = false;
  let exponent_negative = false;
  let exponent_part = 0n;
  let fractional_digits = 0;
  let mantissa = 0n;
  let significant_digits = 0;
  let seen_nonzero = false;
  const _bind$2 = negative ? start + 1 | 0 : start;
  let _tmp$2 = _bind$2;
  while (true) {
    const i = _tmp$2;
    if (i < end) {
      _L: {
        _L$2: {
          const _bind$3 = ctx.input;
          const _bind$4 = _bind$3.str.charCodeAt(_bind$3.start + i | 0);
          if (_bind$4 >= 48 && _bind$4 <= 57) {
            const digit = _bind$4 - 48 | 0;
            if (has_exponent) {
              if (BigInt.asIntN(64, exponent_part) < BigInt.asIntN(64, 100000n)) {
                const next_exponent = BigInt.asUintN(64, BigInt.asUintN(64, exponent_part * 10n) + BigInt.asUintN(64, BigInt(digit)));
                exponent_part = BigInt.asIntN(64, next_exponent) > BigInt.asIntN(64, 100000n) ? 100000n : next_exponent;
              }
            } else {
              if (has_decimal) {
                fractional_digits = fractional_digits + 1 | 0;
              }
              if (digit !== 0 || seen_nonzero) {
                seen_nonzero = true;
                significant_digits = significant_digits + 1 | 0;
                if (significant_digits <= 19) {
                  mantissa = BigInt.asUintN(64, BigInt.asUintN(64, mantissa * 10n) + BigInt.asUintN(64, BigInt(digit >>> 0)));
                }
              }
            }
          } else {
            if (_bind$4 === 46) {
              has_decimal = true;
            } else {
              if (_bind$4 === 101) {
                break _L$2;
              } else {
                if (_bind$4 === 69) {
                  break _L$2;
                }
              }
            }
          }
          break _L;
        }
        has_exponent = true;
        if ((i + 1 | 0) < end) {
          const _bind$3 = ctx.input;
          const next = _bind$3.str.charCodeAt(_bind$3.start + (i + 1 | 0) | 0);
          if (next === 45) {
            exponent_negative = true;
          }
        }
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const exponent_part$2 = exponent_negative ? BigInt.asUintN(64, -exponent_part) : exponent_part;
  return new _M0TPC14json14JsonNumberScan(negative, !has_decimal && !has_exponent, mantissa, BigInt.asUintN(64, exponent_part$2 - BigInt.asUintN(64, BigInt(fractional_digits))), significant_digits > 19);
}
function _M0MPC14json12ParseContext18lex__number__value(ctx, start, end) {
  const scan = _M0MPC14json12ParseContext18scan__json__number(ctx, start, end);
  if (scan.is_integer) {
    if (!scan.many_digits && (BigInt.asUintN(64, scan.exponent) === BigInt.asUintN(64, 0n) && BigInt.asUintN(64, scan.mantissa) <= BigInt.asUintN(64, 9007199254740991n))) {
      const v = $f64_convert_i64(BigInt.asIntN(64, scan.mantissa));
      const value = scan.negative ? -v : v;
      const _bind = undefined;
      return new _M0TPC14json11LexedNumber(_bind, value);
    }
    return _M0MPC14json12ParseContext17lex__integer__end(ctx, start, end);
  }
  const fast = _M0MPC14json14JsonNumberScan17try__fast__double(scan);
  if (!(fast !== fast)) {
    const _bind = undefined;
    return new _M0TPC14json11LexedNumber(_bind, fast);
  }
  if (!scan.many_digits) {
    const fast$2 = _M0FPC28internal7strconv20try__eisel__lemire64(scan.mantissa, scan.exponent, scan.negative);
    if (!(fast$2 !== fast$2)) {
      const _bind = undefined;
      return new _M0TPC14json11LexedNumber(_bind, fast$2);
    }
  }
  const s = _M0MPC16string10StringView12unsafe__view(ctx.input, start, end);
  let _try_err;
  _L: {
    const _bind = _M0FPC28internal7strconv13parse__double(s);
    let d;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      d = _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
    const _bind$2 = undefined;
    return new _M0TPC14json11LexedNumber(_bind$2, d);
  }
  if (scan.negative) {
    const _bind = s;
    return new _M0TPC14json11LexedNumber(_bind, _M0FPC16double13neg__infinity);
  } else {
    const _bind = s;
    return new _M0TPC14json11LexedNumber(_bind, _M0FPC16double8infinity);
  }
}
function _M0MPC14json12ParseContext16lex__number__end(ctx, start, end) {
  const number = _M0MPC14json12ParseContext18lex__number__value(ctx, start, end);
  if (ctx.preserve_number_repr) {
    const _bind = number.value;
    const _bind$2 = _M0MPC16string10StringView12unsafe__view(ctx.input, start, end);
    return new _M0TPC14json11LexedNumber(_bind$2, _bind);
  } else {
    return number;
  }
}
function _M0MPC14json12ParseContext20reject__char_2einnerGcE(ctx, blame) {
  if (ctx.offset < ctx.end_offset) {
    const _tmp$2 = ctx.offset;
    const _bind = _M0MPC16string10StringView9get__char(ctx.input, ctx.offset);
    let _tmp$3;
    if (_bind === -1) {
      _tmp$3 = 1;
    } else {
      const _Some = _bind;
      const _c = _Some;
      const _p$2 = _c;
      _tmp$3 = _p$2 <= 65535 ? 1 : 2;
    }
    ctx.offset = _tmp$2 + _tmp$3 | 0;
    return _M0MPC14json12ParseContext21invalid__char_2einnerGcE(ctx, blame - ctx.offset | 0);
  } else {
    return new _M0DTPC16result6ResultGcRPC14json10ParseErrorE3Err(_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__);
  }
}
function _M0MPC14json12ParseContext20reject__char_2einnerGiE(ctx, blame) {
  if (ctx.offset < ctx.end_offset) {
    const _tmp$2 = ctx.offset;
    const _bind = _M0MPC16string10StringView9get__char(ctx.input, ctx.offset);
    let _tmp$3;
    if (_bind === -1) {
      _tmp$3 = 1;
    } else {
      const _Some = _bind;
      const _c = _Some;
      const _p$2 = _c;
      _tmp$3 = _p$2 <= 65535 ? 1 : 2;
    }
    ctx.offset = _tmp$2 + _tmp$3 | 0;
    return _M0MPC14json12ParseContext21invalid__char_2einnerGiE(ctx, blame - ctx.offset | 0);
  } else {
    return new _M0DTPC16result6ResultGiRPC14json10ParseErrorE3Err(_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__);
  }
}
function _M0MPC14json12ParseContext20reject__char_2einnerGuE(ctx, blame) {
  if (ctx.offset < ctx.end_offset) {
    const _tmp$2 = ctx.offset;
    const _bind = _M0MPC16string10StringView9get__char(ctx.input, ctx.offset);
    let _tmp$3;
    if (_bind === -1) {
      _tmp$3 = 1;
    } else {
      const _Some = _bind;
      const _c = _Some;
      const _p$2 = _c;
      _tmp$3 = _p$2 <= 65535 ? 1 : 2;
    }
    ctx.offset = _tmp$2 + _tmp$3 | 0;
    return _M0MPC14json12ParseContext21invalid__char_2einnerGuE(ctx, blame - ctx.offset | 0);
  } else {
    return new _M0DTPC16result6ResultGuRPC14json10ParseErrorE3Err(_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__);
  }
}
function _M0MPC14json12ParseContext12reject__charGcE(ctx, blame$46$opt) {
  let blame;
  if (blame$46$opt === undefined) {
    blame = ctx.offset;
  } else {
    const _Some = blame$46$opt;
    blame = _Some;
  }
  return _M0MPC14json12ParseContext20reject__char_2einnerGcE(ctx, blame);
}
function _M0MPC14json12ParseContext12reject__charGiE(ctx, blame$46$opt) {
  let blame;
  if (blame$46$opt === undefined) {
    blame = ctx.offset;
  } else {
    const _Some = blame$46$opt;
    blame = _Some;
  }
  return _M0MPC14json12ParseContext20reject__char_2einnerGiE(ctx, blame);
}
function _M0MPC14json12ParseContext16lex__hex__digits(ctx, n) {
  let _tmp$2;
  let _tmp$3 = 0;
  let _tmp$4 = 0;
  while (true) {
    const _ = _tmp$3;
    const r = _tmp$4;
    if (_ < n) {
      if (ctx.offset < ctx.end_offset) {
        const _bind = ctx.input;
        const unit = _bind.str.charCodeAt(_bind.start + ctx.offset | 0);
        let d;
        if (unit >= 48 && unit <= 57) {
          d = unit - 48 | 0;
        } else {
          if (unit >= 65 && unit <= 70) {
            d = (unit - 65 | 0) + 10 | 0;
          } else {
            if (unit >= 97 && unit <= 102) {
              d = (unit - 97 | 0) + 10 | 0;
            } else {
              const _bind$2 = _M0MPC14json12ParseContext12reject__charGiE(ctx, undefined);
              if (_bind$2.$tag === 1) {
                const _ok = _bind$2;
                d = _ok._0;
              } else {
                return _bind$2;
              }
            }
          }
        }
        ctx.offset = ctx.offset + 1 | 0;
        _tmp$3 = _ + 1 | 0;
        _tmp$4 = r << 4 | d;
        continue;
      } else {
        return new _M0DTPC16result6ResultGiRPC14json10ParseErrorE3Err(_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__);
      }
    } else {
      _tmp$2 = r;
      break;
    }
  }
  return new _M0DTPC16result6ResultGiRPC14json10ParseErrorE2Ok(_tmp$2);
}
function _M0MPC14json12ParseContext19unpaired__surrogateGcE(ctx, escape_start) {
  return _M0MPC14json12ParseContext21invalid__char_2einnerGcE(ctx, escape_start - ctx.offset | 0);
}
function _M0MPC14json12ParseContext20lex__unicode__escape(ctx) {
  const escape_start = ctx.offset - 2 | 0;
  const _bind = _M0MPC14json12ParseContext16lex__hex__digits(ctx, 4);
  let first;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    first = _ok._0;
  } else {
    return _bind;
  }
  if (first >= 55296 && first <= 56319) {
    _L: {
      const _bind$2 = _M0MPC16string10StringView3get(ctx.input, ctx.offset);
      if (_bind$2 === -1) {
        break _L;
      } else {
        const _Some = _bind$2;
        const _x = _Some;
        if (_x === 92) {
          const _scanner_data_461 = ctx.input;
          const _scanner_data_start_462 = _scanner_data_461.start;
          const _scan_cursor_467 = ctx.offset;
          if (_scan_cursor_467 >>> 0 > (_scanner_data_461.end - _scanner_data_461.start | 0) >>> 0) {
            $panic("lexscan: cursor is out of range");
          }
          let _cursor_458 = _scanner_data_start_462 + _scan_cursor_467 | 0;
          const _input_end_460 = _scanner_data_start_462 + (_scanner_data_461.end - _scanner_data_461.start | 0) | 0;
          const _start_459 = _cursor_458;
          let _accept_state_463 = -1;
          let _match_end_464 = -1;
          let _labelled_block_result;
          _L$2: {
            if (_cursor_458 < _input_end_460) {
              const _next_char_466 = _scanner_data_461.str.charCodeAt(_cursor_458);
              _cursor_458 = _cursor_458 + 1 | 0;
              if (_next_char_466 < 93) {
                if (_next_char_466 < 92) {
                  _labelled_block_result = undefined;
                  break _L$2;
                } else {
                  if (_cursor_458 < _input_end_460) {
                    if (_scanner_data_461.str.charCodeAt(_cursor_458) === 117) {
                      _cursor_458 = _cursor_458 + 1 | 0;
                      _accept_state_463 = 1;
                      _match_end_464 = _cursor_458;
                      _labelled_block_result = undefined;
                      break _L$2;
                    } else {
                      _labelled_block_result = undefined;
                      break _L$2;
                    }
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                }
              } else {
                if (_next_char_466 > 56319) {
                  if (_next_char_466 < 57344) {
                    _accept_state_463 = 0;
                    _match_end_464 = _cursor_458;
                    _labelled_block_result = undefined;
                    break _L$2;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            } else {
              _labelled_block_result = undefined;
              break _L$2;
            }
          }
          const _bind$3 = _accept_state_463;
          switch (_bind$3) {
            case 1: {
              const _p$2 = _match_end_464 - _scanner_data_start_462 | 0;
              ctx.offset = _p$2;
              break;
            }
            case 0: {
              $panic("lexscan: cursor is inside a surrogate pair");
              break;
            }
            default: {
              const _p$3 = _start_459 - _scanner_data_start_462 | 0;
              ctx.offset = _p$3;
              ctx.offset = ctx.offset + 1 | 0;
              const _bind$4 = _M0MPC14json12ParseContext20reject__char_2einnerGuE(ctx, escape_start);
              if (_bind$4.$tag === 1) {
                const _ok = _bind$4;
                _ok._0;
              } else {
                return _bind$4;
              }
            }
          }
          const _bind$5 = _M0MPC14json12ParseContext16lex__hex__digits(ctx, 4);
          let second;
          if (_bind$5.$tag === 1) {
            const _ok = _bind$5;
            second = _ok._0;
          } else {
            return _bind$5;
          }
          return second >= 56320 && second <= 57343 ? new _M0DTPC16result6ResultGcRPC14json10ParseErrorE2Ok(((first << 10) + second | 0) - 56613888 | 0) : _M0MPC14json12ParseContext19unpaired__surrogateGcE(ctx, escape_start);
        } else {
          break _L;
        }
      }
    }
    return _M0MPC14json12ParseContext20reject__char_2einnerGcE(ctx, escape_start);
  } else {
    return first >= 56320 && first <= 57343 ? _M0MPC14json12ParseContext19unpaired__surrogateGcE(ctx, escape_start) : new _M0DTPC16result6ResultGcRPC14json10ParseErrorE2Ok(first);
  }
}
function _M0MPC14json12ParseContext11lex__escape(ctx) {
  const i = ctx.offset;
  if (i < ctx.end_offset) {
    const _bind = ctx.input;
    const escape = _bind.str.charCodeAt(_bind.start + i | 0);
    ctx.offset = i + 1 | 0;
    _L: {
      switch (escape) {
        case 98: {
          return new _M0DTPC16result6ResultGcRPC14json10ParseErrorE2Ok(8);
        }
        case 102: {
          return new _M0DTPC16result6ResultGcRPC14json10ParseErrorE2Ok(12);
        }
        case 110: {
          return new _M0DTPC16result6ResultGcRPC14json10ParseErrorE2Ok(10);
        }
        case 114: {
          return new _M0DTPC16result6ResultGcRPC14json10ParseErrorE2Ok(13);
        }
        case 116: {
          return new _M0DTPC16result6ResultGcRPC14json10ParseErrorE2Ok(9);
        }
        case 34: {
          break _L;
        }
        case 92: {
          break _L;
        }
        case 47: {
          break _L;
        }
        case 117: {
          return _M0MPC14json12ParseContext20lex__unicode__escape(ctx);
        }
        default: {
          ctx.offset = i;
          return _M0MPC14json12ParseContext12reject__charGcE(ctx, undefined);
        }
      }
    }
    return new _M0DTPC16result6ResultGcRPC14json10ParseErrorE2Ok(escape);
  } else {
    return new _M0DTPC16result6ResultGcRPC14json10ParseErrorE3Err(_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__);
  }
}
function _M0MPC14json12ParseContext17lex__string__slow(ctx, run_start) {
  const end = ctx.end_offset;
  const _p$2 = end - run_start | 0;
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(_p$2 < 32 ? _p$2 : 32);
  const _p$3 = ctx.input;
  const base = _p$3.start;
  const _p$4 = ctx.input;
  const input = _p$4.str;
  let _tmp$2 = ctx.offset;
  let _tmp$3 = run_start;
  let _tmp$4 = 0;
  while (true) {
    const i = _tmp$2;
    const start = _tmp$3;
    if (i < end) {
      const unit = input.charCodeAt(base + i | 0);
      if (unit <= 92) {
        if (unit < 32) {
          ctx.offset = i + 1 | 0;
          const _bind = _M0MPC14json12ParseContext21invalid__char_2einnerGuE(ctx, -1);
          if (_bind.$tag === 1) {
            const _ok = _bind;
            _ok._0;
          } else {
            return _bind;
          }
        }
        if (unit === 34 || unit === 92) {
          if (start < i) {
            _M0IPB13StringBuilderPB6Logger11write__view(buf, new _M0TPC16string10StringView(input, base + start | 0, base + i | 0));
          }
          if (unit === 34) {
            ctx.offset = i + 1 | 0;
            break;
          }
          ctx.offset = i + 1 | 0;
          const _bind = _M0MPC14json12ParseContext11lex__escape(ctx);
          let _tmp$5;
          if (_bind.$tag === 1) {
            const _ok = _bind;
            _tmp$5 = _ok._0;
          } else {
            return _bind;
          }
          _M0IPB13StringBuilderPB6Logger11write__char(buf, _tmp$5);
          _tmp$2 = ctx.offset;
          _tmp$3 = ctx.offset;
          _tmp$4 = ctx.offset + 32 | 0;
          continue;
        }
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      return new _M0DTPC16result6ResultGsRPC14json10ParseErrorE3Err(_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__);
    }
  }
  return new _M0DTPC16result6ResultGsRPC14json10ParseErrorE2Ok(buf.val);
}
function _M0MPC14json12ParseContext11lex__string(ctx) {
  const string_start = ctx.offset;
  const end = ctx.end_offset;
  let _tmp$2 = string_start;
  while (true) {
    const i = _tmp$2;
    if (i < end) {
      const _bind = ctx.input;
      const c = _bind.str.charCodeAt(_bind.start + i | 0);
      if (c === 34) {
        ctx.offset = i + 1 | 0;
        const _p$2 = ctx.input;
        const base = _p$2.start;
        const _p$3 = ctx.input;
        return new _M0DTPC16result6ResultGsRPC14json10ParseErrorE2Ok(_p$3.str.substring(base + string_start | 0, base + i | 0));
      } else {
        if (c === 92) {
          ctx.offset = i;
          const _bind$2 = _M0MPC14json12ParseContext17lex__string__slow(ctx, string_start);
          let _tmp$3;
          if (_bind$2.$tag === 1) {
            const _ok = _bind$2;
            _tmp$3 = _ok._0;
          } else {
            return _bind$2;
          }
          return new _M0DTPC16result6ResultGsRPC14json10ParseErrorE2Ok(_tmp$3);
        } else {
          if (c < 32) {
            ctx.offset = i + 1 | 0;
            const _bind$2 = _M0MPC14json12ParseContext21invalid__char_2einnerGuE(ctx, -1);
            if (_bind$2.$tag === 1) {
              const _ok = _bind$2;
              _ok._0;
            } else {
              return _bind$2;
            }
          }
        }
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGsRPC14json10ParseErrorE3Err(_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__);
}
function _M0MPC14json12ParseContext16unexpected__charGORPC14json4JsonE(ctx) {
  if (ctx.offset < ctx.end_offset) {
    return _M0MPC14json12ParseContext21invalid__char_2einnerGORPC14json4JsonE(ctx, 0);
  } else {
    return new _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE3Err(_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__);
  }
}
function _M0MPC14json12ParseContext16unexpected__charGsE(ctx) {
  if (ctx.offset < ctx.end_offset) {
    return _M0MPC14json12ParseContext21invalid__char_2einnerGsE(ctx, 0);
  } else {
    return new _M0DTPC16result6ResultGsRPC14json10ParseErrorE3Err(_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__);
  }
}
function _M0MPC14json12ParseContext16unexpected__charGuE(ctx) {
  if (ctx.offset < ctx.end_offset) {
    return _M0MPC14json12ParseContext21invalid__char_2einnerGuE(ctx, 0);
  } else {
    return new _M0DTPC16result6ResultGuRPC14json10ParseErrorE3Err(_M0DTPC15error5Error51moonbitlang_2fcore_2fjson_2eParseError_2eInvalidEof__);
  }
}
function _M0MPC14json12ParseContext17unexpected__tokenGORPC14json4JsonE(ctx) {
  _M0MPC14json12ParseContext21lex__skip__whitespace(ctx);
  return _M0MPC14json12ParseContext16unexpected__charGORPC14json4JsonE(ctx);
}
function _M0MPC14json12ParseContext17unexpected__tokenGsE(ctx) {
  _M0MPC14json12ParseContext21lex__skip__whitespace(ctx);
  return _M0MPC14json12ParseContext16unexpected__charGsE(ctx);
}
function _M0MPC14json12ParseContext17unexpected__tokenGuE(ctx) {
  _M0MPC14json12ParseContext21lex__skip__whitespace(ctx);
  return _M0MPC14json12ParseContext16unexpected__charGuE(ctx);
}
function _M0MPC14json12ParseContext10lex__value(ctx) {
  const _scanner_data_280 = ctx.input;
  const _scanner_data_start_281 = _scanner_data_280.start;
  const _scan_cursor_315 = ctx.offset;
  if (_scan_cursor_315 >>> 0 > (_scanner_data_280.end - _scanner_data_280.start | 0) >>> 0) {
    $panic("lexscan: cursor is out of range");
  }
  let _cursor_277 = _scanner_data_start_281 + _scan_cursor_315 | 0;
  const _input_end_279 = _scanner_data_start_281 + (_scanner_data_280.end - _scanner_data_280.start | 0) | 0;
  const _start_278 = _cursor_277;
  let _accept_state_282 = -1;
  let _match_end_283 = -1;
  let _match_tag_saver_0_284 = -1;
  let _tag_0_297 = -1;
  let _labelled_block_result;
  _L: {
    let _labelled_block_result$2;
    _L$2: {
      let _labelled_block_result$3;
      _L$3: {
        let _labelled_block_result$4;
        _L$4: {
          let _labelled_block_result$5;
          _L$5: {
            let _labelled_block_result$6;
            _L$6: {
              let _labelled_block_result$7;
              _L$7: {
                let _labelled_block_result$8;
                _L$8: {
                  let _labelled_block_result$9;
                  _L$9: {
                    let _labelled_block_result$10;
                    _L$10: {
                      let _labelled_block_result$11;
                      _L$11: {
                        let _labelled_block_result$12;
                        _L$12: {
                          _tag_0_297 = _cursor_277;
                          if (_cursor_277 < _input_end_279) {
                            let _labelled_block_result$13;
                            _L$13: {
                              const _next_char_301 = _scanner_data_280.str.charCodeAt(_cursor_277);
                              _cursor_277 = _cursor_277 + 1 | 0;
                              if (_next_char_301 < 58) {
                                if (_next_char_301 < 33) {
                                  if (_next_char_301 < 13) {
                                    if (_next_char_301 >= 9 && _next_char_301 <= 10) {
                                      _labelled_block_result$13 = undefined;
                                      break _L$13;
                                    } else {
                                      _labelled_block_result = undefined;
                                      break _L;
                                    }
                                  } else {
                                    if (_next_char_301 > 13) {
                                      if (_next_char_301 < 32) {
                                        _labelled_block_result = undefined;
                                        break _L;
                                      } else {
                                        _labelled_block_result$13 = undefined;
                                        break _L$13;
                                      }
                                    } else {
                                      _labelled_block_result$13 = undefined;
                                      break _L$13;
                                    }
                                  }
                                } else {
                                  if (_next_char_301 > 33) {
                                    if (_next_char_301 < 46) {
                                      if (_next_char_301 < 35) {
                                        _labelled_block_result$10 = undefined;
                                        break _L$10;
                                      } else {
                                        if (_next_char_301 > 44) {
                                          _labelled_block_result$12 = undefined;
                                          break _L$12;
                                        } else {
                                          _labelled_block_result = undefined;
                                          break _L;
                                        }
                                      }
                                    } else {
                                      if (_next_char_301 > 47) {
                                        if (_next_char_301 < 49) {
                                          _labelled_block_result$9 = undefined;
                                          break _L$9;
                                        } else {
                                          _labelled_block_result$11 = undefined;
                                          break _L$11;
                                        }
                                      } else {
                                        _labelled_block_result = undefined;
                                        break _L;
                                      }
                                    }
                                  } else {
                                    _labelled_block_result = undefined;
                                    break _L;
                                  }
                                }
                              } else {
                                if (_next_char_301 > 90) {
                                  if (_next_char_301 < 116) {
                                    if (_next_char_301 < 103) {
                                      if (_next_char_301 < 92) {
                                        _labelled_block_result$3 = undefined;
                                        break _L$3;
                                      } else {
                                        if (_next_char_301 > 101) {
                                          _labelled_block_result$2 = undefined;
                                          break _L$2;
                                        } else {
                                          _labelled_block_result = undefined;
                                          break _L;
                                        }
                                      }
                                    } else {
                                      if (_next_char_301 > 109) {
                                        if (_next_char_301 < 111) {
                                          _labelled_block_result$4 = undefined;
                                          break _L$4;
                                        } else {
                                          _labelled_block_result = undefined;
                                          break _L;
                                        }
                                      } else {
                                        _labelled_block_result = undefined;
                                        break _L;
                                      }
                                    }
                                  } else {
                                    if (_next_char_301 > 116) {
                                      if (_next_char_301 < 124) {
                                        if (_next_char_301 < 123) {
                                          _labelled_block_result = undefined;
                                          break _L;
                                        } else {
                                          _labelled_block_result$3 = undefined;
                                          break _L$3;
                                        }
                                      } else {
                                        if (_next_char_301 > 56319) {
                                          if (_next_char_301 < 57344) {
                                            _accept_state_282 = 0;
                                            _match_end_283 = _cursor_277;
                                            _labelled_block_result = undefined;
                                            break _L;
                                          } else {
                                            _labelled_block_result = undefined;
                                            break _L;
                                          }
                                        } else {
                                          _labelled_block_result = undefined;
                                          break _L;
                                        }
                                      }
                                    } else {
                                      _labelled_block_result$7 = undefined;
                                      break _L$7;
                                    }
                                  }
                                } else {
                                  _labelled_block_result = undefined;
                                  break _L;
                                }
                              }
                            }
                            while (true) {
                              _tag_0_297 = _cursor_277;
                              if (_cursor_277 < _input_end_279) {
                                let _labelled_block_result$14;
                                _L$14: {
                                  const _next_char_299 = _scanner_data_280.str.charCodeAt(_cursor_277);
                                  _cursor_277 = _cursor_277 + 1 | 0;
                                  if (_next_char_299 < 49) {
                                    if (_next_char_299 < 33) {
                                      if (_next_char_299 < 13) {
                                        if (_next_char_299 >= 9 && _next_char_299 <= 10) {
                                          _labelled_block_result$14 = undefined;
                                          break _L$14;
                                        } else {
                                          _labelled_block_result = undefined;
                                          break _L;
                                        }
                                      } else {
                                        if (_next_char_299 > 13) {
                                          if (_next_char_299 < 32) {
                                            _labelled_block_result = undefined;
                                            break _L;
                                          } else {
                                            _labelled_block_result$14 = undefined;
                                            break _L$14;
                                          }
                                        } else {
                                          _labelled_block_result$14 = undefined;
                                          break _L$14;
                                        }
                                      }
                                    } else {
                                      if (_next_char_299 > 33) {
                                        if (_next_char_299 < 45) {
                                          if (_next_char_299 < 35) {
                                            _labelled_block_result$10 = undefined;
                                            break _L$10;
                                          } else {
                                            _labelled_block_result = undefined;
                                            break _L;
                                          }
                                        } else {
                                          if (_next_char_299 > 45) {
                                            if (_next_char_299 < 48) {
                                              _labelled_block_result = undefined;
                                              break _L;
                                            } else {
                                              _labelled_block_result$9 = undefined;
                                              break _L$9;
                                            }
                                          } else {
                                            _labelled_block_result$12 = undefined;
                                            break _L$12;
                                          }
                                        }
                                      } else {
                                        _labelled_block_result = undefined;
                                        break _L;
                                      }
                                    }
                                  } else {
                                    if (_next_char_299 > 57) {
                                      if (_next_char_299 < 110) {
                                        if (_next_char_299 < 92) {
                                          if (_next_char_299 < 91) {
                                            _labelled_block_result = undefined;
                                            break _L;
                                          } else {
                                            _labelled_block_result$3 = undefined;
                                            break _L$3;
                                          }
                                        } else {
                                          if (_next_char_299 > 101) {
                                            if (_next_char_299 < 103) {
                                              _labelled_block_result$2 = undefined;
                                              break _L$2;
                                            } else {
                                              _labelled_block_result = undefined;
                                              break _L;
                                            }
                                          } else {
                                            _labelled_block_result = undefined;
                                            break _L;
                                          }
                                        }
                                      } else {
                                        if (_next_char_299 > 110) {
                                          if (_next_char_299 < 117) {
                                            if (_next_char_299 < 116) {
                                              _labelled_block_result = undefined;
                                              break _L;
                                            } else {
                                              _labelled_block_result$7 = undefined;
                                              break _L$7;
                                            }
                                          } else {
                                            if (_next_char_299 > 122) {
                                              if (_next_char_299 < 124) {
                                                _labelled_block_result$3 = undefined;
                                                break _L$3;
                                              } else {
                                                _labelled_block_result = undefined;
                                                break _L;
                                              }
                                            } else {
                                              _labelled_block_result = undefined;
                                              break _L;
                                            }
                                          }
                                        } else {
                                          _labelled_block_result$4 = undefined;
                                          break _L$4;
                                        }
                                      }
                                    } else {
                                      _labelled_block_result$11 = undefined;
                                      break _L$11;
                                    }
                                  }
                                }
                                continue;
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            }
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        }
                        _accept_state_282 = 1;
                        _match_end_283 = _cursor_277;
                        if (_cursor_277 < _input_end_279) {
                          const _next_char_303 = _scanner_data_280.str.charCodeAt(_cursor_277);
                          _cursor_277 = _cursor_277 + 1 | 0;
                          if (_next_char_303 < 49) {
                            if (_next_char_303 < 48) {
                              _labelled_block_result = undefined;
                              break _L;
                            } else {
                              _labelled_block_result$9 = undefined;
                              break _L$9;
                            }
                          } else {
                            if (_next_char_303 > 57) {
                              _labelled_block_result = undefined;
                              break _L;
                            } else {
                              _labelled_block_result$11 = undefined;
                              break _L$11;
                            }
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      }
                      while (true) {
                        _match_tag_saver_0_284 = _tag_0_297;
                        _accept_state_282 = 2;
                        _match_end_283 = _cursor_277;
                        if (_cursor_277 < _input_end_279) {
                          const _next_char_305 = _scanner_data_280.str.charCodeAt(_cursor_277);
                          _cursor_277 = _cursor_277 + 1 | 0;
                          if (_next_char_305 < 58) {
                            if (_next_char_305 < 47) {
                              if (_next_char_305 < 46) {
                                _labelled_block_result = undefined;
                                break _L;
                              } else {
                                _labelled_block_result$8 = undefined;
                                break _L$8;
                              }
                            } else {
                              if (_next_char_305 > 47) {
                                continue;
                              } else {
                                _labelled_block_result = undefined;
                                break _L;
                              }
                            }
                          } else {
                            if (_next_char_305 > 68) {
                              if (_next_char_305 < 101) {
                                if (_next_char_305 < 70) {
                                  _labelled_block_result$6 = undefined;
                                  break _L$6;
                                } else {
                                  _labelled_block_result = undefined;
                                  break _L;
                                }
                              } else {
                                if (_next_char_305 > 101) {
                                  _labelled_block_result = undefined;
                                  break _L;
                                } else {
                                  _labelled_block_result$6 = undefined;
                                  break _L$6;
                                }
                              }
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      }
                    }
                    _accept_state_282 = 3;
                    _match_end_283 = _cursor_277;
                    _labelled_block_result = undefined;
                    break _L;
                  }
                  _match_tag_saver_0_284 = _tag_0_297;
                  _accept_state_282 = 2;
                  _match_end_283 = _cursor_277;
                  if (_cursor_277 < _input_end_279) {
                    const _next_char_306 = _scanner_data_280.str.charCodeAt(_cursor_277);
                    _cursor_277 = _cursor_277 + 1 | 0;
                    if (_next_char_306 < 69) {
                      if (_next_char_306 === 46) {
                        _labelled_block_result$8 = undefined;
                        break _L$8;
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    } else {
                      if (_next_char_306 > 69) {
                        if (_next_char_306 === 101) {
                          _labelled_block_result$6 = undefined;
                          break _L$6;
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      } else {
                        _labelled_block_result$6 = undefined;
                        break _L$6;
                      }
                    }
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                }
                _accept_state_282 = 4;
                _match_end_283 = _cursor_277;
                if (_cursor_277 < _input_end_279) {
                  const _next_char_309 = _scanner_data_280.str.charCodeAt(_cursor_277);
                  _cursor_277 = _cursor_277 + 1 | 0;
                  if (_next_char_309 >= 48 && _next_char_309 <= 57) {
                    while (true) {
                      _match_tag_saver_0_284 = _tag_0_297;
                      _accept_state_282 = 2;
                      _match_end_283 = _cursor_277;
                      if (_cursor_277 < _input_end_279) {
                        const _next_char_308 = _scanner_data_280.str.charCodeAt(_cursor_277);
                        _cursor_277 = _cursor_277 + 1 | 0;
                        if (_next_char_308 < 69) {
                          if (_next_char_308 >= 48 && _next_char_308 <= 57) {
                            continue;
                          } else {
                            _labelled_block_result = undefined;
                            break _L;
                          }
                        } else {
                          if (_next_char_308 > 69) {
                            if (_next_char_308 === 101) {
                              _labelled_block_result$6 = undefined;
                              break _L$6;
                            } else {
                              _labelled_block_result = undefined;
                              break _L;
                            }
                          } else {
                            _labelled_block_result$6 = undefined;
                            break _L$6;
                          }
                        }
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    }
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              }
              _accept_state_282 = 5;
              _match_end_283 = _cursor_277;
              if (_cursor_277 < _input_end_279) {
                if (_scanner_data_280.str.charCodeAt(_cursor_277) === 114) {
                  _cursor_277 = _cursor_277 + 1 | 0;
                  _accept_state_282 = 5;
                  _match_end_283 = _cursor_277;
                  if (_cursor_277 < _input_end_279) {
                    if (_scanner_data_280.str.charCodeAt(_cursor_277) === 117) {
                      _cursor_277 = _cursor_277 + 1 | 0;
                      _accept_state_282 = 5;
                      _match_end_283 = _cursor_277;
                      if (_cursor_277 < _input_end_279) {
                        if (_scanner_data_280.str.charCodeAt(_cursor_277) === 101) {
                          _cursor_277 = _cursor_277 + 1 | 0;
                          _accept_state_282 = 6;
                          _match_end_283 = _cursor_277;
                          _labelled_block_result = undefined;
                          break _L;
                        } else {
                          _labelled_block_result = undefined;
                          break _L;
                        }
                      } else {
                        _labelled_block_result = undefined;
                        break _L;
                      }
                    } else {
                      _labelled_block_result = undefined;
                      break _L;
                    }
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            }
            _accept_state_282 = 7;
            _match_end_283 = _cursor_277;
            if (_cursor_277 < _input_end_279) {
              let _labelled_block_result$7;
              _L$7: {
                const _next_char_311 = _scanner_data_280.str.charCodeAt(_cursor_277);
                _cursor_277 = _cursor_277 + 1 | 0;
                if (_next_char_311 < 45) {
                  if (_next_char_311 === 43) {
                    _labelled_block_result$7 = undefined;
                    break _L$7;
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                } else {
                  if (_next_char_311 > 45) {
                    if (_next_char_311 >= 48 && _next_char_311 <= 57) {
                      _labelled_block_result$5 = undefined;
                      break _L$5;
                    } else {
                      _labelled_block_result = undefined;
                      break _L;
                    }
                  } else {
                    _labelled_block_result$7 = undefined;
                    break _L$7;
                  }
                }
              }
              _accept_state_282 = 7;
              _match_end_283 = _cursor_277;
              if (_cursor_277 < _input_end_279) {
                const _next_char_310 = _scanner_data_280.str.charCodeAt(_cursor_277);
                _cursor_277 = _cursor_277 + 1 | 0;
                if (_next_char_310 >= 48 && _next_char_310 <= 57) {
                  _labelled_block_result$5 = undefined;
                  break _L$5;
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            } else {
              _labelled_block_result = undefined;
              break _L;
            }
          }
          while (true) {
            _match_tag_saver_0_284 = _tag_0_297;
            _accept_state_282 = 2;
            _match_end_283 = _cursor_277;
            if (_cursor_277 < _input_end_279) {
              const _next_char_314 = _scanner_data_280.str.charCodeAt(_cursor_277);
              _cursor_277 = _cursor_277 + 1 | 0;
              if (_next_char_314 >= 48 && _next_char_314 <= 57) {
                continue;
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            } else {
              _labelled_block_result = undefined;
              break _L;
            }
          }
        }
        _accept_state_282 = 5;
        _match_end_283 = _cursor_277;
        if (_cursor_277 < _input_end_279) {
          if (_scanner_data_280.str.charCodeAt(_cursor_277) === 117) {
            _cursor_277 = _cursor_277 + 1 | 0;
            _accept_state_282 = 5;
            _match_end_283 = _cursor_277;
            if (_cursor_277 < _input_end_279) {
              if (_scanner_data_280.str.charCodeAt(_cursor_277) === 108) {
                _cursor_277 = _cursor_277 + 1 | 0;
                _accept_state_282 = 5;
                _match_end_283 = _cursor_277;
                if (_cursor_277 < _input_end_279) {
                  if (_scanner_data_280.str.charCodeAt(_cursor_277) === 108) {
                    _cursor_277 = _cursor_277 + 1 | 0;
                    _accept_state_282 = 8;
                    _match_end_283 = _cursor_277;
                    _labelled_block_result = undefined;
                    break _L;
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            } else {
              _labelled_block_result = undefined;
              break _L;
            }
          } else {
            _labelled_block_result = undefined;
            break _L;
          }
        } else {
          _labelled_block_result = undefined;
          break _L;
        }
      }
      _accept_state_282 = 9;
      _match_end_283 = _cursor_277;
      _labelled_block_result = undefined;
      break _L;
    }
    _accept_state_282 = 5;
    _match_end_283 = _cursor_277;
    if (_cursor_277 < _input_end_279) {
      if (_scanner_data_280.str.charCodeAt(_cursor_277) === 97) {
        _cursor_277 = _cursor_277 + 1 | 0;
        _accept_state_282 = 5;
        _match_end_283 = _cursor_277;
        if (_cursor_277 < _input_end_279) {
          if (_scanner_data_280.str.charCodeAt(_cursor_277) === 108) {
            _cursor_277 = _cursor_277 + 1 | 0;
            _accept_state_282 = 5;
            _match_end_283 = _cursor_277;
            if (_cursor_277 < _input_end_279) {
              if (_scanner_data_280.str.charCodeAt(_cursor_277) === 115) {
                _cursor_277 = _cursor_277 + 1 | 0;
                _accept_state_282 = 5;
                _match_end_283 = _cursor_277;
                if (_cursor_277 < _input_end_279) {
                  if (_scanner_data_280.str.charCodeAt(_cursor_277) === 101) {
                    _cursor_277 = _cursor_277 + 1 | 0;
                    _accept_state_282 = 10;
                    _match_end_283 = _cursor_277;
                    _labelled_block_result = undefined;
                    break _L;
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            } else {
              _labelled_block_result = undefined;
              break _L;
            }
          } else {
            _labelled_block_result = undefined;
            break _L;
          }
        } else {
          _labelled_block_result = undefined;
          break _L;
        }
      } else {
        _labelled_block_result = undefined;
        break _L;
      }
    } else {
      _labelled_block_result = undefined;
      break _L;
    }
  }
  const _bind = _accept_state_282;
  switch (_bind) {
    case 9: {
      const _p$2 = _match_end_283 - _scanner_data_start_281 | 0;
      ctx.offset = _p$2;
      return new _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE2Ok(undefined);
    }
    case 3: {
      const _p$3 = _match_end_283 - _scanner_data_start_281 | 0;
      ctx.offset = _p$3;
      const _bind$2 = _M0MPC14json12ParseContext11lex__string(ctx);
      let _p$4;
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _p$4 = _ok._0;
      } else {
        return _bind$2;
      }
      return new _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE2Ok(new _M0DTPC14json4Json6String(_p$4));
    }
    case 2: {
      const num_start = _match_tag_saver_0_284;
      const num_end = _match_end_283;
      const _p$5 = _match_end_283 - _scanner_data_start_281 | 0;
      ctx.offset = _p$5;
      const num_end$2 = ctx.offset;
      const _bind$3 = _M0MPC14json12ParseContext16lex__number__end(ctx, num_end$2 - (num_end - num_start | 0) | 0, num_end$2);
      const _n = _bind$3.value;
      const _repr = _bind$3.repr;
      const repr = _M0MPC16option6Option3mapGRPC16string10StringViewsE(_repr, (repr$2) => _M0MPC16string10StringView9to__owned(repr$2));
      return new _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE2Ok(new _M0DTPC14json4Json6Number(_n, repr));
    }
    case 8: {
      const _p$6 = _match_end_283 - _scanner_data_start_281 | 0;
      ctx.offset = _p$6;
      return new _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE2Ok(_M0FPC14json4null);
    }
    case 6: {
      const _p$7 = _match_end_283 - _scanner_data_start_281 | 0;
      ctx.offset = _p$7;
      return new _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE2Ok(_M0DTPC14json4Json4True__);
    }
    case 10: {
      const _p$8 = _match_end_283 - _scanner_data_start_281 | 0;
      ctx.offset = _p$8;
      return new _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE2Ok(_M0DTPC14json4Json5False__);
    }
    case 1: {
      const _p$9 = _match_end_283 - _scanner_data_start_281 | 0;
      ctx.offset = _p$9;
      return _M0MPC14json12ParseContext16unexpected__charGORPC14json4JsonE(ctx);
    }
    case 4: {
      const _p$10 = _match_end_283 - _scanner_data_start_281 | 0;
      ctx.offset = _p$10;
      return _M0MPC14json12ParseContext16unexpected__charGORPC14json4JsonE(ctx);
    }
    case 7: {
      const _p$11 = _match_end_283 - _scanner_data_start_281 | 0;
      ctx.offset = _p$11;
      return _M0MPC14json12ParseContext16unexpected__charGORPC14json4JsonE(ctx);
    }
    case 5: {
      const _p$12 = _match_end_283 - _scanner_data_start_281 | 0;
      ctx.offset = _p$12;
      return _M0MPC14json12ParseContext16unexpected__charGORPC14json4JsonE(ctx);
    }
    case 0: {
      return new _M0DTPC16result6ResultGORPC14json4JsonRPC14json10ParseErrorE2Ok($panic("lexscan: cursor is inside a surrogate pair"));
    }
    default: {
      const _p$13 = _start_278 - _scanner_data_start_281 | 0;
      ctx.offset = _p$13;
      return _M0MPC14json12ParseContext17unexpected__tokenGORPC14json4JsonE(ctx);
    }
  }
}
function _M0MPC14json12ParseContext12make_2einner(input, reject_duplicate_keys, preserve_number_repr) {
  return new _M0TPC14json12ParseContext(0, input, input.end - input.start | 0, reject_duplicate_keys, preserve_number_repr);
}
function _M0MPC14json12ParseContext26lex__empty__container__end(ctx, close) {
  _M0MPC14json12ParseContext21lex__skip__whitespace(ctx);
  let _tmp$2;
  if (ctx.offset < ctx.end_offset) {
    const _bind = ctx.input;
    _tmp$2 = _bind.str.charCodeAt(_bind.start + ctx.offset | 0) === close;
  } else {
    _tmp$2 = false;
  }
  if (_tmp$2) {
    ctx.offset = ctx.offset + 1 | 0;
    return true;
  } else {
    return false;
  }
}
function _M0MPC14json12ParseContext19lex__property__name(ctx, map) {
  const _scanner_data_640 = ctx.input;
  const _scanner_data_start_641 = _scanner_data_640.start;
  const _scan_cursor_651 = ctx.offset;
  if (_scan_cursor_651 >>> 0 > (_scanner_data_640.end - _scanner_data_640.start | 0) >>> 0) {
    $panic("lexscan: cursor is out of range");
  }
  let _cursor_637 = _scanner_data_start_641 + _scan_cursor_651 | 0;
  const _input_end_639 = _scanner_data_start_641 + (_scanner_data_640.end - _scanner_data_640.start | 0) | 0;
  const _start_638 = _cursor_637;
  let _accept_state_642 = -1;
  let _match_end_643 = -1;
  let _labelled_block_result;
  _L: {
    let _labelled_block_result$2;
    _L$2: {
      if (_cursor_637 < _input_end_639) {
        let _labelled_block_result$3;
        _L$3: {
          const _next_char_649 = _scanner_data_640.str.charCodeAt(_cursor_637);
          _cursor_637 = _cursor_637 + 1 | 0;
          if (_next_char_649 < 32) {
            if (_next_char_649 < 11) {
              if (_next_char_649 < 9) {
                _labelled_block_result = undefined;
                break _L;
              } else {
                _labelled_block_result$3 = undefined;
                break _L$3;
              }
            } else {
              if (_next_char_649 > 12) {
                if (_next_char_649 < 14) {
                  _labelled_block_result$3 = undefined;
                  break _L$3;
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              } else {
                _labelled_block_result = undefined;
                break _L;
              }
            }
          } else {
            if (_next_char_649 > 32) {
              if (_next_char_649 < 35) {
                if (_next_char_649 < 34) {
                  _labelled_block_result = undefined;
                  break _L;
                } else {
                  _labelled_block_result$2 = undefined;
                  break _L$2;
                }
              } else {
                if (_next_char_649 > 56319) {
                  if (_next_char_649 < 57344) {
                    _accept_state_642 = 0;
                    _match_end_643 = _cursor_637;
                    _labelled_block_result = undefined;
                    break _L;
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              }
            } else {
              _labelled_block_result$3 = undefined;
              break _L$3;
            }
          }
        }
        while (true) {
          if (_cursor_637 < _input_end_639) {
            let _labelled_block_result$4;
            _L$4: {
              const _next_char_647 = _scanner_data_640.str.charCodeAt(_cursor_637);
              _cursor_637 = _cursor_637 + 1 | 0;
              if (_next_char_647 < 14) {
                if (_next_char_647 < 11) {
                  if (_next_char_647 < 9) {
                    _labelled_block_result = undefined;
                    break _L;
                  } else {
                    _labelled_block_result$4 = undefined;
                    break _L$4;
                  }
                } else {
                  if (_next_char_647 > 12) {
                    _labelled_block_result$4 = undefined;
                    break _L$4;
                  } else {
                    _labelled_block_result = undefined;
                    break _L;
                  }
                }
              } else {
                if (_next_char_647 > 31) {
                  if (_next_char_647 < 34) {
                    if (_next_char_647 < 33) {
                      _labelled_block_result$4 = undefined;
                      break _L$4;
                    } else {
                      _labelled_block_result = undefined;
                      break _L;
                    }
                  } else {
                    if (_next_char_647 > 34) {
                      _labelled_block_result = undefined;
                      break _L;
                    } else {
                      _labelled_block_result$2 = undefined;
                      break _L$2;
                    }
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L;
                }
              }
            }
            continue;
          } else {
            _labelled_block_result = undefined;
            break _L;
          }
        }
      } else {
        _labelled_block_result = undefined;
        break _L;
      }
    }
    _accept_state_642 = 1;
    _match_end_643 = _cursor_637;
    _labelled_block_result = undefined;
    break _L;
  }
  const _bind = _accept_state_642;
  switch (_bind) {
    case 1: {
      const _p$2 = _match_end_643 - _scanner_data_start_641 | 0;
      ctx.offset = _p$2;
      break;
    }
    case 0: {
      $panic("lexscan: cursor is inside a surrogate pair");
      break;
    }
    default: {
      const _p$3 = _start_638 - _scanner_data_start_641 | 0;
      ctx.offset = _p$3;
      const _bind$2 = _M0MPC14json12ParseContext17unexpected__tokenGuE(ctx);
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _ok._0;
      } else {
        return _bind$2;
      }
    }
  }
  const offset = ctx.offset - 1 | 0;
  const _bind$3 = _M0MPC14json12ParseContext11lex__string(ctx);
  let name;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    name = _ok._0;
  } else {
    return _bind$3;
  }
  if (ctx.reject_duplicate_keys && _M0MPB3Map8containsGsRPC14json4JsonE(map, name)) {
    return new _M0DTPC16result6ResultGsRPC14json10ParseErrorE3Err(new _M0DTPC15error5Error53moonbitlang_2fcore_2fjson_2eParseError_2eDuplicateKey(_M0FPC14json20offset__to__position(ctx.input, offset), name));
  }
  const _scanner_data_674 = ctx.input;
  const _scanner_data_start_675 = _scanner_data_674.start;
  const _scan_cursor_685 = ctx.offset;
  if (_scan_cursor_685 >>> 0 > (_scanner_data_674.end - _scanner_data_674.start | 0) >>> 0) {
    $panic("lexscan: cursor is out of range");
  }
  let _cursor_671 = _scanner_data_start_675 + _scan_cursor_685 | 0;
  const _input_end_673 = _scanner_data_start_675 + (_scanner_data_674.end - _scanner_data_674.start | 0) | 0;
  const _start_672 = _cursor_671;
  let _accept_state_676 = -1;
  let _match_end_677 = -1;
  let _labelled_block_result$2;
  _L$2: {
    let _labelled_block_result$3;
    _L$3: {
      if (_cursor_671 < _input_end_673) {
        let _labelled_block_result$4;
        _L$4: {
          const _next_char_683 = _scanner_data_674.str.charCodeAt(_cursor_671);
          _cursor_671 = _cursor_671 + 1 | 0;
          if (_next_char_683 < 32) {
            if (_next_char_683 < 11) {
              if (_next_char_683 < 9) {
                _labelled_block_result$2 = undefined;
                break _L$2;
              } else {
                _labelled_block_result$4 = undefined;
                break _L$4;
              }
            } else {
              if (_next_char_683 > 12) {
                if (_next_char_683 < 14) {
                  _labelled_block_result$4 = undefined;
                  break _L$4;
                } else {
                  _labelled_block_result$2 = undefined;
                  break _L$2;
                }
              } else {
                _labelled_block_result$2 = undefined;
                break _L$2;
              }
            }
          } else {
            if (_next_char_683 > 32) {
              if (_next_char_683 < 59) {
                if (_next_char_683 < 58) {
                  _labelled_block_result$2 = undefined;
                  break _L$2;
                } else {
                  _labelled_block_result$3 = undefined;
                  break _L$3;
                }
              } else {
                if (_next_char_683 > 56319) {
                  if (_next_char_683 < 57344) {
                    _accept_state_676 = 0;
                    _match_end_677 = _cursor_671;
                    _labelled_block_result$2 = undefined;
                    break _L$2;
                  } else {
                    _labelled_block_result$2 = undefined;
                    break _L$2;
                  }
                } else {
                  _labelled_block_result$2 = undefined;
                  break _L$2;
                }
              }
            } else {
              _labelled_block_result$4 = undefined;
              break _L$4;
            }
          }
        }
        while (true) {
          if (_cursor_671 < _input_end_673) {
            let _labelled_block_result$5;
            _L$5: {
              const _next_char_681 = _scanner_data_674.str.charCodeAt(_cursor_671);
              _cursor_671 = _cursor_671 + 1 | 0;
              if (_next_char_681 < 14) {
                if (_next_char_681 < 11) {
                  if (_next_char_681 < 9) {
                    _labelled_block_result$2 = undefined;
                    break _L$2;
                  } else {
                    _labelled_block_result$5 = undefined;
                    break _L$5;
                  }
                } else {
                  if (_next_char_681 > 12) {
                    _labelled_block_result$5 = undefined;
                    break _L$5;
                  } else {
                    _labelled_block_result$2 = undefined;
                    break _L$2;
                  }
                }
              } else {
                if (_next_char_681 > 31) {
                  if (_next_char_681 < 58) {
                    if (_next_char_681 < 33) {
                      _labelled_block_result$5 = undefined;
                      break _L$5;
                    } else {
                      _labelled_block_result$2 = undefined;
                      break _L$2;
                    }
                  } else {
                    if (_next_char_681 > 58) {
                      _labelled_block_result$2 = undefined;
                      break _L$2;
                    } else {
                      _labelled_block_result$3 = undefined;
                      break _L$3;
                    }
                  }
                } else {
                  _labelled_block_result$2 = undefined;
                  break _L$2;
                }
              }
            }
            continue;
          } else {
            _labelled_block_result$2 = undefined;
            break _L$2;
          }
        }
      } else {
        _labelled_block_result$2 = undefined;
        break _L$2;
      }
    }
    _accept_state_676 = 1;
    _match_end_677 = _cursor_671;
    _labelled_block_result$2 = undefined;
    break _L$2;
  }
  const _bind$4 = _accept_state_676;
  switch (_bind$4) {
    case 1: {
      const _p$4 = _match_end_677 - _scanner_data_start_675 | 0;
      ctx.offset = _p$4;
      return new _M0DTPC16result6ResultGsRPC14json10ParseErrorE2Ok(name);
    }
    case 0: {
      return new _M0DTPC16result6ResultGsRPC14json10ParseErrorE2Ok($panic("lexscan: cursor is inside a surrogate pair"));
    }
    default: {
      const _p$5 = _start_672 - _scanner_data_start_675 | 0;
      ctx.offset = _p$5;
      return _M0MPC14json12ParseContext17unexpected__tokenGsE(ctx);
    }
  }
}
function _M0MPC14json12ParseContext18stack__safe__parse(ctx, stack) {
  let _tmp$2;
  let _tmp$3 = stack;
  _L: while (true) {
    const stack$2 = _tmp$3;
    const _bind = _M0MPC14json12ParseContext10lex__value(ctx);
    let _bind$2;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _bind$2 = _ok._0;
    } else {
      return _bind;
    }
    let value;
    if (_bind$2 === undefined) {
      const _bind$3 = ctx.input;
      if (_bind$3.str.charCodeAt(_bind$3.start + (ctx.offset - 1 | 0) | 0) === 123) {
        const _bind$4 = [];
        const map = _M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind$4, 0, 0), undefined);
        if (_M0MPC14json12ParseContext26lex__empty__container__end(ctx, 125)) {
          value = new _M0DTPC14json4Json6Object(map);
        } else {
          const _bind$5 = _M0MPC14json12ParseContext19lex__property__name(ctx, map);
          let last_key;
          if (_bind$5.$tag === 1) {
            const _ok = _bind$5;
            last_key = _ok._0;
          } else {
            return _bind$5;
          }
          _tmp$3 = new _M0DTPC14json11ParserStack12InsideObject(map, last_key, stack$2);
          continue;
        }
      } else {
        const vec = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
        if (_M0MPC14json12ParseContext26lex__empty__container__end(ctx, 93)) {
          value = new _M0DTPC14json4Json5Array(vec);
        } else {
          _tmp$3 = new _M0DTPC14json11ParserStack11InsideArray(vec, stack$2);
          continue;
        }
      }
    } else {
      const _Some = _bind$2;
      value = _Some;
    }
    let _tmp$4 = value;
    let _tmp$5 = stack$2;
    _L$2: while (true) {
      const value$2 = _tmp$4;
      const stack$3 = _tmp$5;
      switch (stack$3.$tag) {
        case 0: {
          _tmp$2 = value$2;
          break _L;
        }
        case 1: {
          const _InsideArray = stack$3;
          const _vec = _InsideArray._0;
          const _next = _InsideArray._1;
          _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(_vec, value$2);
          const _scanner_data_524 = ctx.input;
          const _scanner_data_start_525 = _scanner_data_524.start;
          const _scan_cursor_536 = ctx.offset;
          if (_scan_cursor_536 >>> 0 > (_scanner_data_524.end - _scanner_data_524.start | 0) >>> 0) {
            $panic("lexscan: cursor is out of range");
          }
          let _cursor_521 = _scanner_data_start_525 + _scan_cursor_536 | 0;
          const _input_end_523 = _scanner_data_start_525 + (_scanner_data_524.end - _scanner_data_524.start | 0) | 0;
          const _start_522 = _cursor_521;
          let _accept_state_526 = -1;
          let _match_end_527 = -1;
          let _labelled_block_result;
          _L$3: {
            let _labelled_block_result$2;
            _L$4: {
              let _labelled_block_result$3;
              _L$5: {
                if (_cursor_521 < _input_end_523) {
                  let _labelled_block_result$4;
                  _L$6: {
                    const _next_char_534 = _scanner_data_524.str.charCodeAt(_cursor_521);
                    _cursor_521 = _cursor_521 + 1 | 0;
                    if (_next_char_534 < 33) {
                      if (_next_char_534 < 13) {
                        if (_next_char_534 >= 9 && _next_char_534 <= 10) {
                          _labelled_block_result$4 = undefined;
                          break _L$6;
                        } else {
                          _labelled_block_result = undefined;
                          break _L$3;
                        }
                      } else {
                        if (_next_char_534 > 13) {
                          if (_next_char_534 < 32) {
                            _labelled_block_result = undefined;
                            break _L$3;
                          } else {
                            _labelled_block_result$4 = undefined;
                            break _L$6;
                          }
                        } else {
                          _labelled_block_result$4 = undefined;
                          break _L$6;
                        }
                      }
                    } else {
                      if (_next_char_534 > 43) {
                        if (_next_char_534 < 94) {
                          if (_next_char_534 < 45) {
                            _labelled_block_result$2 = undefined;
                            break _L$4;
                          } else {
                            if (_next_char_534 > 92) {
                              _labelled_block_result$3 = undefined;
                              break _L$5;
                            } else {
                              _labelled_block_result = undefined;
                              break _L$3;
                            }
                          }
                        } else {
                          if (_next_char_534 > 56319) {
                            if (_next_char_534 < 57344) {
                              _accept_state_526 = 0;
                              _match_end_527 = _cursor_521;
                              _labelled_block_result = undefined;
                              break _L$3;
                            } else {
                              _labelled_block_result = undefined;
                              break _L$3;
                            }
                          } else {
                            _labelled_block_result = undefined;
                            break _L$3;
                          }
                        }
                      } else {
                        _labelled_block_result = undefined;
                        break _L$3;
                      }
                    }
                  }
                  while (true) {
                    if (_cursor_521 < _input_end_523) {
                      let _labelled_block_result$5;
                      _L$7: {
                        const _next_char_532 = _scanner_data_524.str.charCodeAt(_cursor_521);
                        _cursor_521 = _cursor_521 + 1 | 0;
                        if (_next_char_532 < 32) {
                          if (_next_char_532 < 11) {
                            if (_next_char_532 < 9) {
                              _labelled_block_result = undefined;
                              break _L$3;
                            } else {
                              _labelled_block_result$5 = undefined;
                              break _L$7;
                            }
                          } else {
                            if (_next_char_532 > 12) {
                              if (_next_char_532 < 14) {
                                _labelled_block_result$5 = undefined;
                                break _L$7;
                              } else {
                                _labelled_block_result = undefined;
                                break _L$3;
                              }
                            } else {
                              _labelled_block_result = undefined;
                              break _L$3;
                            }
                          }
                        } else {
                          if (_next_char_532 > 32) {
                            if (_next_char_532 < 45) {
                              if (_next_char_532 < 44) {
                                _labelled_block_result = undefined;
                                break _L$3;
                              } else {
                                _labelled_block_result$2 = undefined;
                                break _L$4;
                              }
                            } else {
                              if (_next_char_532 > 92) {
                                if (_next_char_532 < 94) {
                                  _labelled_block_result$3 = undefined;
                                  break _L$5;
                                } else {
                                  _labelled_block_result = undefined;
                                  break _L$3;
                                }
                              } else {
                                _labelled_block_result = undefined;
                                break _L$3;
                              }
                            }
                          } else {
                            _labelled_block_result$5 = undefined;
                            break _L$7;
                          }
                        }
                      }
                      continue;
                    } else {
                      _labelled_block_result = undefined;
                      break _L$3;
                    }
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$3;
                }
              }
              _accept_state_526 = 1;
              _match_end_527 = _cursor_521;
              _labelled_block_result = undefined;
              break _L$3;
            }
            _accept_state_526 = 2;
            _match_end_527 = _cursor_521;
            _labelled_block_result = undefined;
            break _L$3;
          }
          const _bind$3 = _accept_state_526;
          switch (_bind$3) {
            case 2: {
              const _p$2 = _match_end_527 - _scanner_data_start_525 | 0;
              ctx.offset = _p$2;
              _tmp$3 = stack$3;
              continue _L;
            }
            case 1: {
              const _p$3 = _match_end_527 - _scanner_data_start_525 | 0;
              ctx.offset = _p$3;
              _tmp$4 = new _M0DTPC14json4Json5Array(_vec);
              _tmp$5 = _next;
              continue _L$2;
            }
            case 0: {
              $panic("lexscan: cursor is inside a surrogate pair");
              break;
            }
            default: {
              const _p$4 = _start_522 - _scanner_data_start_525 | 0;
              ctx.offset = _p$4;
              const _bind$4 = _M0MPC14json12ParseContext17unexpected__tokenGuE(ctx);
              if (_bind$4.$tag === 1) {
                const _ok = _bind$4;
                _ok._0;
              } else {
                return _bind$4;
              }
            }
          }
          break;
        }
        default: {
          const _InsideObject = stack$3;
          const _map = _InsideObject._0;
          const _last_key = _InsideObject._1;
          const _next$2 = _InsideObject._2;
          _M0MPB3Map3setGsRPC14json4JsonE(_map, _last_key, value$2);
          const _scanner_data_562 = ctx.input;
          const _scanner_data_start_563 = _scanner_data_562.start;
          const _scan_cursor_574 = ctx.offset;
          if (_scan_cursor_574 >>> 0 > (_scanner_data_562.end - _scanner_data_562.start | 0) >>> 0) {
            $panic("lexscan: cursor is out of range");
          }
          let _cursor_559 = _scanner_data_start_563 + _scan_cursor_574 | 0;
          const _input_end_561 = _scanner_data_start_563 + (_scanner_data_562.end - _scanner_data_562.start | 0) | 0;
          const _start_560 = _cursor_559;
          let _accept_state_564 = -1;
          let _match_end_565 = -1;
          let _labelled_block_result$2;
          _L$4: {
            let _labelled_block_result$3;
            _L$5: {
              let _labelled_block_result$4;
              _L$6: {
                if (_cursor_559 < _input_end_561) {
                  let _labelled_block_result$5;
                  _L$7: {
                    const _next_char_572 = _scanner_data_562.str.charCodeAt(_cursor_559);
                    _cursor_559 = _cursor_559 + 1 | 0;
                    if (_next_char_572 < 33) {
                      if (_next_char_572 < 13) {
                        if (_next_char_572 >= 9 && _next_char_572 <= 10) {
                          _labelled_block_result$5 = undefined;
                          break _L$7;
                        } else {
                          _labelled_block_result$2 = undefined;
                          break _L$4;
                        }
                      } else {
                        if (_next_char_572 > 13) {
                          if (_next_char_572 < 32) {
                            _labelled_block_result$2 = undefined;
                            break _L$4;
                          } else {
                            _labelled_block_result$5 = undefined;
                            break _L$7;
                          }
                        } else {
                          _labelled_block_result$5 = undefined;
                          break _L$7;
                        }
                      }
                    } else {
                      if (_next_char_572 > 43) {
                        if (_next_char_572 < 126) {
                          if (_next_char_572 < 45) {
                            _labelled_block_result$3 = undefined;
                            break _L$5;
                          } else {
                            if (_next_char_572 > 124) {
                              _labelled_block_result$4 = undefined;
                              break _L$6;
                            } else {
                              _labelled_block_result$2 = undefined;
                              break _L$4;
                            }
                          }
                        } else {
                          if (_next_char_572 > 56319) {
                            if (_next_char_572 < 57344) {
                              _accept_state_564 = 0;
                              _match_end_565 = _cursor_559;
                              _labelled_block_result$2 = undefined;
                              break _L$4;
                            } else {
                              _labelled_block_result$2 = undefined;
                              break _L$4;
                            }
                          } else {
                            _labelled_block_result$2 = undefined;
                            break _L$4;
                          }
                        }
                      } else {
                        _labelled_block_result$2 = undefined;
                        break _L$4;
                      }
                    }
                  }
                  while (true) {
                    if (_cursor_559 < _input_end_561) {
                      let _labelled_block_result$6;
                      _L$8: {
                        const _next_char_570 = _scanner_data_562.str.charCodeAt(_cursor_559);
                        _cursor_559 = _cursor_559 + 1 | 0;
                        if (_next_char_570 < 32) {
                          if (_next_char_570 < 11) {
                            if (_next_char_570 < 9) {
                              _labelled_block_result$2 = undefined;
                              break _L$4;
                            } else {
                              _labelled_block_result$6 = undefined;
                              break _L$8;
                            }
                          } else {
                            if (_next_char_570 > 12) {
                              if (_next_char_570 < 14) {
                                _labelled_block_result$6 = undefined;
                                break _L$8;
                              } else {
                                _labelled_block_result$2 = undefined;
                                break _L$4;
                              }
                            } else {
                              _labelled_block_result$2 = undefined;
                              break _L$4;
                            }
                          }
                        } else {
                          if (_next_char_570 > 32) {
                            if (_next_char_570 < 45) {
                              if (_next_char_570 < 44) {
                                _labelled_block_result$2 = undefined;
                                break _L$4;
                              } else {
                                _labelled_block_result$3 = undefined;
                                break _L$5;
                              }
                            } else {
                              if (_next_char_570 > 124) {
                                if (_next_char_570 < 126) {
                                  _labelled_block_result$4 = undefined;
                                  break _L$6;
                                } else {
                                  _labelled_block_result$2 = undefined;
                                  break _L$4;
                                }
                              } else {
                                _labelled_block_result$2 = undefined;
                                break _L$4;
                              }
                            }
                          } else {
                            _labelled_block_result$6 = undefined;
                            break _L$8;
                          }
                        }
                      }
                      continue;
                    } else {
                      _labelled_block_result$2 = undefined;
                      break _L$4;
                    }
                  }
                } else {
                  _labelled_block_result$2 = undefined;
                  break _L$4;
                }
              }
              _accept_state_564 = 1;
              _match_end_565 = _cursor_559;
              _labelled_block_result$2 = undefined;
              break _L$4;
            }
            _accept_state_564 = 2;
            _match_end_565 = _cursor_559;
            _labelled_block_result$2 = undefined;
            break _L$4;
          }
          const _bind$5 = _accept_state_564;
          switch (_bind$5) {
            case 2: {
              const _p$5 = _match_end_565 - _scanner_data_start_563 | 0;
              ctx.offset = _p$5;
              const _bind$6 = _M0MPC14json12ParseContext19lex__property__name(ctx, _map);
              let _tmp$6;
              if (_bind$6.$tag === 1) {
                const _ok = _bind$6;
                _tmp$6 = _ok._0;
              } else {
                return _bind$6;
              }
              _InsideObject._1 = _tmp$6;
              _tmp$3 = stack$3;
              continue _L;
            }
            case 1: {
              const _p$6 = _match_end_565 - _scanner_data_start_563 | 0;
              ctx.offset = _p$6;
              _tmp$4 = new _M0DTPC14json4Json6Object(_map);
              _tmp$5 = _next$2;
              continue _L$2;
            }
            case 0: {
              $panic("lexscan: cursor is inside a surrogate pair");
              break;
            }
            default: {
              const _p$7 = _start_560 - _scanner_data_start_563 | 0;
              ctx.offset = _p$7;
              const _bind$7 = _M0MPC14json12ParseContext17unexpected__tokenGuE(ctx);
              if (_bind$7.$tag === 1) {
                const _ok = _bind$7;
                _ok._0;
              } else {
                return _bind$7;
              }
            }
          }
        }
      }
      continue;
    }
    continue;
  }
  return new _M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE2Ok(_tmp$2);
}
function _M0MPC14json12ParseContext16parse__container(ctx, remaining_available_depth) {
  const _bind = ctx.input;
  if (_bind.str.charCodeAt(_bind.start + (ctx.offset - 1 | 0) | 0) === 123) {
    return _M0MPC14json12ParseContext13parse__object(ctx, remaining_available_depth);
  } else {
    return _M0MPC14json12ParseContext12parse__array(ctx, remaining_available_depth);
  }
}
function _M0MPC14json12ParseContext12parse__array(ctx, remaining_available_depth) {
  const vec = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  if (_M0MPC14json12ParseContext26lex__empty__container__end(ctx, 93)) {
    return new _M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE2Ok(new _M0DTPC14json4Json5Array(vec));
  }
  if (remaining_available_depth <= 0) {
    const _bind = _M0MPC14json12ParseContext18stack__safe__parse(ctx, new _M0DTPC14json11ParserStack11InsideArray(vec, _M0DTPC14json11ParserStack9Outermost__));
    let _tmp$2;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _tmp$2 = _ok._0;
    } else {
      return _bind;
    }
    return new _M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE2Ok(_tmp$2);
  }
  const child_remaining_available_depth = remaining_available_depth - 1 | 0;
  let _tmp$2;
  _L: while (true) {
    const _bind = _M0MPC14json12ParseContext10lex__value(ctx);
    let _bind$2;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _bind$2 = _ok._0;
    } else {
      return _bind;
    }
    let value;
    if (_bind$2 === undefined) {
      const _bind$3 = _M0MPC14json12ParseContext16parse__container(ctx, child_remaining_available_depth);
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        value = _ok._0;
      } else {
        return _bind$3;
      }
    } else {
      const _Some = _bind$2;
      value = _Some;
    }
    _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(vec, value);
    const _scanner_data_604 = ctx.input;
    const _scanner_data_start_605 = _scanner_data_604.start;
    const _scan_cursor_616 = ctx.offset;
    if (_scan_cursor_616 >>> 0 > (_scanner_data_604.end - _scanner_data_604.start | 0) >>> 0) {
      $panic("lexscan: cursor is out of range");
    }
    let _cursor_601 = _scanner_data_start_605 + _scan_cursor_616 | 0;
    const _input_end_603 = _scanner_data_start_605 + (_scanner_data_604.end - _scanner_data_604.start | 0) | 0;
    const _start_602 = _cursor_601;
    let _accept_state_606 = -1;
    let _match_end_607 = -1;
    let _labelled_block_result;
    _L$2: {
      let _labelled_block_result$2;
      _L$3: {
        let _labelled_block_result$3;
        _L$4: {
          if (_cursor_601 < _input_end_603) {
            let _labelled_block_result$4;
            _L$5: {
              const _next_char_614 = _scanner_data_604.str.charCodeAt(_cursor_601);
              _cursor_601 = _cursor_601 + 1 | 0;
              if (_next_char_614 < 33) {
                if (_next_char_614 < 13) {
                  if (_next_char_614 >= 9 && _next_char_614 <= 10) {
                    _labelled_block_result$4 = undefined;
                    break _L$5;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  if (_next_char_614 > 13) {
                    if (_next_char_614 < 32) {
                      _labelled_block_result = undefined;
                      break _L$2;
                    } else {
                      _labelled_block_result$4 = undefined;
                      break _L$5;
                    }
                  } else {
                    _labelled_block_result$4 = undefined;
                    break _L$5;
                  }
                }
              } else {
                if (_next_char_614 > 43) {
                  if (_next_char_614 < 94) {
                    if (_next_char_614 < 45) {
                      _labelled_block_result$2 = undefined;
                      break _L$3;
                    } else {
                      if (_next_char_614 > 92) {
                        _labelled_block_result$3 = undefined;
                        break _L$4;
                      } else {
                        _labelled_block_result = undefined;
                        break _L$2;
                      }
                    }
                  } else {
                    if (_next_char_614 > 56319) {
                      if (_next_char_614 < 57344) {
                        _accept_state_606 = 0;
                        _match_end_607 = _cursor_601;
                        _labelled_block_result = undefined;
                        break _L$2;
                      } else {
                        _labelled_block_result = undefined;
                        break _L$2;
                      }
                    } else {
                      _labelled_block_result = undefined;
                      break _L$2;
                    }
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            }
            while (true) {
              if (_cursor_601 < _input_end_603) {
                let _labelled_block_result$5;
                _L$6: {
                  const _next_char_612 = _scanner_data_604.str.charCodeAt(_cursor_601);
                  _cursor_601 = _cursor_601 + 1 | 0;
                  if (_next_char_612 < 32) {
                    if (_next_char_612 < 11) {
                      if (_next_char_612 < 9) {
                        _labelled_block_result = undefined;
                        break _L$2;
                      } else {
                        _labelled_block_result$5 = undefined;
                        break _L$6;
                      }
                    } else {
                      if (_next_char_612 > 12) {
                        if (_next_char_612 < 14) {
                          _labelled_block_result$5 = undefined;
                          break _L$6;
                        } else {
                          _labelled_block_result = undefined;
                          break _L$2;
                        }
                      } else {
                        _labelled_block_result = undefined;
                        break _L$2;
                      }
                    }
                  } else {
                    if (_next_char_612 > 32) {
                      if (_next_char_612 < 45) {
                        if (_next_char_612 < 44) {
                          _labelled_block_result = undefined;
                          break _L$2;
                        } else {
                          _labelled_block_result$2 = undefined;
                          break _L$3;
                        }
                      } else {
                        if (_next_char_612 > 92) {
                          if (_next_char_612 < 94) {
                            _labelled_block_result$3 = undefined;
                            break _L$4;
                          } else {
                            _labelled_block_result = undefined;
                            break _L$2;
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L$2;
                        }
                      }
                    } else {
                      _labelled_block_result$5 = undefined;
                      break _L$6;
                    }
                  }
                }
                continue;
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
          } else {
            _labelled_block_result = undefined;
            break _L$2;
          }
        }
        _accept_state_606 = 1;
        _match_end_607 = _cursor_601;
        _labelled_block_result = undefined;
        break _L$2;
      }
      _accept_state_606 = 2;
      _match_end_607 = _cursor_601;
      _labelled_block_result = undefined;
      break _L$2;
    }
    const _bind$3 = _accept_state_606;
    switch (_bind$3) {
      case 2: {
        const _p$2 = _match_end_607 - _scanner_data_start_605 | 0;
        ctx.offset = _p$2;
        continue _L;
      }
      case 1: {
        const _p$3 = _match_end_607 - _scanner_data_start_605 | 0;
        ctx.offset = _p$3;
        _tmp$2 = new _M0DTPC14json4Json5Array(vec);
        break _L;
      }
      case 0: {
        $panic("lexscan: cursor is inside a surrogate pair");
        break;
      }
      default: {
        const _p$4 = _start_602 - _scanner_data_start_605 | 0;
        ctx.offset = _p$4;
        const _bind$4 = _M0MPC14json12ParseContext17unexpected__tokenGuE(ctx);
        if (_bind$4.$tag === 1) {
          const _ok = _bind$4;
          _ok._0;
        } else {
          return _bind$4;
        }
      }
    }
    continue;
  }
  return new _M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE2Ok(_tmp$2);
}
function _M0MPC14json12ParseContext13parse__object(ctx, remaining_available_depth) {
  const _bind = [];
  const map = _M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind, 0, 0), undefined);
  if (_M0MPC14json12ParseContext26lex__empty__container__end(ctx, 125)) {
    return new _M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE2Ok(new _M0DTPC14json4Json6Object(map));
  }
  if (remaining_available_depth <= 0) {
    const _bind$2 = _M0MPC14json12ParseContext19lex__property__name(ctx, map);
    let name;
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      name = _ok._0;
    } else {
      return _bind$2;
    }
    const _bind$3 = _M0MPC14json12ParseContext18stack__safe__parse(ctx, new _M0DTPC14json11ParserStack12InsideObject(map, name, _M0DTPC14json11ParserStack9Outermost__));
    let _tmp$2;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _tmp$2 = _ok._0;
    } else {
      return _bind$3;
    }
    return new _M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE2Ok(_tmp$2);
  }
  const child_remaining_available_depth = remaining_available_depth - 1 | 0;
  let _tmp$2;
  _L: while (true) {
    const _bind$2 = _M0MPC14json12ParseContext19lex__property__name(ctx, map);
    let name;
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      name = _ok._0;
    } else {
      return _bind$2;
    }
    const _bind$3 = _M0MPC14json12ParseContext10lex__value(ctx);
    let _bind$4;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      _bind$4 = _ok._0;
    } else {
      return _bind$3;
    }
    let _tmp$3;
    if (_bind$4 === undefined) {
      const _bind$5 = _M0MPC14json12ParseContext16parse__container(ctx, child_remaining_available_depth);
      if (_bind$5.$tag === 1) {
        const _ok = _bind$5;
        _tmp$3 = _ok._0;
      } else {
        return _bind$5;
      }
    } else {
      const _Some = _bind$4;
      _tmp$3 = _Some;
    }
    _M0MPB3Map3setGsRPC14json4JsonE(map, name, _tmp$3);
    const _scanner_data_713 = ctx.input;
    const _scanner_data_start_714 = _scanner_data_713.start;
    const _scan_cursor_725 = ctx.offset;
    if (_scan_cursor_725 >>> 0 > (_scanner_data_713.end - _scanner_data_713.start | 0) >>> 0) {
      $panic("lexscan: cursor is out of range");
    }
    let _cursor_710 = _scanner_data_start_714 + _scan_cursor_725 | 0;
    const _input_end_712 = _scanner_data_start_714 + (_scanner_data_713.end - _scanner_data_713.start | 0) | 0;
    const _start_711 = _cursor_710;
    let _accept_state_715 = -1;
    let _match_end_716 = -1;
    let _labelled_block_result;
    _L$2: {
      let _labelled_block_result$2;
      _L$3: {
        let _labelled_block_result$3;
        _L$4: {
          if (_cursor_710 < _input_end_712) {
            let _labelled_block_result$4;
            _L$5: {
              const _next_char_723 = _scanner_data_713.str.charCodeAt(_cursor_710);
              _cursor_710 = _cursor_710 + 1 | 0;
              if (_next_char_723 < 33) {
                if (_next_char_723 < 13) {
                  if (_next_char_723 >= 9 && _next_char_723 <= 10) {
                    _labelled_block_result$4 = undefined;
                    break _L$5;
                  } else {
                    _labelled_block_result = undefined;
                    break _L$2;
                  }
                } else {
                  if (_next_char_723 > 13) {
                    if (_next_char_723 < 32) {
                      _labelled_block_result = undefined;
                      break _L$2;
                    } else {
                      _labelled_block_result$4 = undefined;
                      break _L$5;
                    }
                  } else {
                    _labelled_block_result$4 = undefined;
                    break _L$5;
                  }
                }
              } else {
                if (_next_char_723 > 43) {
                  if (_next_char_723 < 126) {
                    if (_next_char_723 < 45) {
                      _labelled_block_result$2 = undefined;
                      break _L$3;
                    } else {
                      if (_next_char_723 > 124) {
                        _labelled_block_result$3 = undefined;
                        break _L$4;
                      } else {
                        _labelled_block_result = undefined;
                        break _L$2;
                      }
                    }
                  } else {
                    if (_next_char_723 > 56319) {
                      if (_next_char_723 < 57344) {
                        _accept_state_715 = 0;
                        _match_end_716 = _cursor_710;
                        _labelled_block_result = undefined;
                        break _L$2;
                      } else {
                        _labelled_block_result = undefined;
                        break _L$2;
                      }
                    } else {
                      _labelled_block_result = undefined;
                      break _L$2;
                    }
                  }
                } else {
                  _labelled_block_result = undefined;
                  break _L$2;
                }
              }
            }
            while (true) {
              if (_cursor_710 < _input_end_712) {
                let _labelled_block_result$5;
                _L$6: {
                  const _next_char_721 = _scanner_data_713.str.charCodeAt(_cursor_710);
                  _cursor_710 = _cursor_710 + 1 | 0;
                  if (_next_char_721 < 32) {
                    if (_next_char_721 < 11) {
                      if (_next_char_721 < 9) {
                        _labelled_block_result = undefined;
                        break _L$2;
                      } else {
                        _labelled_block_result$5 = undefined;
                        break _L$6;
                      }
                    } else {
                      if (_next_char_721 > 12) {
                        if (_next_char_721 < 14) {
                          _labelled_block_result$5 = undefined;
                          break _L$6;
                        } else {
                          _labelled_block_result = undefined;
                          break _L$2;
                        }
                      } else {
                        _labelled_block_result = undefined;
                        break _L$2;
                      }
                    }
                  } else {
                    if (_next_char_721 > 32) {
                      if (_next_char_721 < 45) {
                        if (_next_char_721 < 44) {
                          _labelled_block_result = undefined;
                          break _L$2;
                        } else {
                          _labelled_block_result$2 = undefined;
                          break _L$3;
                        }
                      } else {
                        if (_next_char_721 > 124) {
                          if (_next_char_721 < 126) {
                            _labelled_block_result$3 = undefined;
                            break _L$4;
                          } else {
                            _labelled_block_result = undefined;
                            break _L$2;
                          }
                        } else {
                          _labelled_block_result = undefined;
                          break _L$2;
                        }
                      }
                    } else {
                      _labelled_block_result$5 = undefined;
                      break _L$6;
                    }
                  }
                }
                continue;
              } else {
                _labelled_block_result = undefined;
                break _L$2;
              }
            }
          } else {
            _labelled_block_result = undefined;
            break _L$2;
          }
        }
        _accept_state_715 = 1;
        _match_end_716 = _cursor_710;
        _labelled_block_result = undefined;
        break _L$2;
      }
      _accept_state_715 = 2;
      _match_end_716 = _cursor_710;
      _labelled_block_result = undefined;
      break _L$2;
    }
    const _bind$5 = _accept_state_715;
    switch (_bind$5) {
      case 2: {
        const _p$2 = _match_end_716 - _scanner_data_start_714 | 0;
        ctx.offset = _p$2;
        continue _L;
      }
      case 1: {
        const _p$3 = _match_end_716 - _scanner_data_start_714 | 0;
        ctx.offset = _p$3;
        _tmp$2 = new _M0DTPC14json4Json6Object(map);
        break _L;
      }
      case 0: {
        $panic("lexscan: cursor is inside a surrogate pair");
        break;
      }
      default: {
        const _p$4 = _start_711 - _scanner_data_start_714 | 0;
        ctx.offset = _p$4;
        const _bind$6 = _M0MPC14json12ParseContext17unexpected__tokenGuE(ctx);
        if (_bind$6.$tag === 1) {
          const _ok = _bind$6;
          _ok._0;
        } else {
          return _bind$6;
        }
      }
    }
    continue;
  }
  return new _M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE2Ok(_tmp$2);
}
function _M0FPC14json13parse_2einner(input, max_nesting_depth, reject_duplicate_keys, preserve_number_repr) {
  const ctx = _M0MPC14json12ParseContext12make_2einner(input, reject_duplicate_keys, preserve_number_repr);
  const _bind = _M0MPC14json12ParseContext10lex__value(ctx);
  let _bind$2;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    _bind$2 = _ok._0;
  } else {
    return _bind;
  }
  let val;
  if (_bind$2 === undefined) {
    const _bind$3 = _M0MPC14json12ParseContext16parse__container(ctx, max_nesting_depth);
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      val = _ok._0;
    } else {
      return _bind$3;
    }
  } else {
    const _Some = _bind$2;
    val = _Some;
  }
  _M0MPC14json12ParseContext21lex__skip__whitespace(ctx);
  return ctx.offset >= ctx.end_offset ? new _M0DTPC16result6ResultGRPC14json4JsonRPC14json10ParseErrorE2Ok(val) : _M0MPC14json12ParseContext21invalid__char_2einnerGsE(ctx, 0);
}
function _M0FPC14json20need__escape__scalar(str, escape_slash, start, end) {
  let _tmp$2 = start;
  while (true) {
    const i = _tmp$2;
    if (i < end) {
      const _p$2 = str.charCodeAt(i);
      if (_p$2 === 34 || (_p$2 === 92 || (_p$2 < 32 || escape_slash && _p$2 === 47))) {
        return true;
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return false;
}
function _M0FPC14json12need__escape(str, escape_slash) {
  return _M0FPC14json20need__escape__scalar(str, escape_slash, 0, str.length);
}
function _M0FPC14json13write__escape(buf, code) {
  switch (code) {
    case 34: {
      const _p$2 = "\\\"";
      buf.val = `${buf.val}${_p$2}`;
      return;
    }
    case 92: {
      const _p$3 = "\\\\";
      buf.val = `${buf.val}${_p$3}`;
      return;
    }
    case 47: {
      const _p$4 = "\\/";
      buf.val = `${buf.val}${_p$4}`;
      return;
    }
    case 10: {
      const _p$5 = "\\n";
      buf.val = `${buf.val}${_p$5}`;
      return;
    }
    case 13: {
      const _p$6 = "\\r";
      buf.val = `${buf.val}${_p$6}`;
      return;
    }
    case 8: {
      const _p$7 = "\\b";
      buf.val = `${buf.val}${_p$7}`;
      return;
    }
    case 9: {
      const _p$8 = "\\t";
      buf.val = `${buf.val}${_p$8}`;
      return;
    }
    case 12: {
      const _p$9 = "\\f";
      buf.val = `${buf.val}${_p$9}`;
      return;
    }
    default: {
      const _p$10 = "\\u00";
      buf.val = `${buf.val}${_p$10}`;
      _M0MPB13StringBuilder13write__objectGsE(buf, _M0MPC14byte4Byte7to__hex(code & 255));
      return;
    }
  }
}
function _M0FPC14json14write__escaped(buf, str, escape_slash) {
  if (!_M0FPC14json12need__escape(str, escape_slash)) {
    buf.val = `${buf.val}${str}`;
    return undefined;
  }
  const _bind = str.length;
  let _tmp$2 = 0;
  let _tmp$3 = 0;
  while (true) {
    const i = _tmp$2;
    const run_start = _tmp$3;
    if (i < _bind) {
      const code = str.charCodeAt(i);
      if (code === 34 || (code === 92 || (code < 32 || escape_slash && code === 47))) {
        _M0IPB13StringBuilderPB6Logger11write__view(buf, _M0MPC16string6String19exact__view_2einner(str, run_start, i));
        _M0FPC14json13write__escape(buf, code);
        _tmp$2 = i + 1 | 0;
        _tmp$3 = i + 1 | 0;
        continue;
      } else {
        _tmp$2 = i + 1 | 0;
        continue;
      }
    } else {
      _M0IPB13StringBuilderPB6Logger11write__view(buf, _M0MPC16string6String19exact__view_2einner(str, run_start, undefined));
      return;
    }
  }
}
function _M0FPC14json13write__indent(buf, cache, level, indent) {
  while (true) {
    if (cache.len <= level) {
      if (cache.len >= 1) {
        const _bind = cache.len - 1 | 0;
        const _last = cache.buf[_bind];
        _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(cache, `${_last}${_M0MPC16string6String6repeat(" ", indent)}`);
      } else {
        _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(cache, "\n");
      }
      continue;
    } else {
      break;
    }
  }
  if (level < 0 || level >= cache.len) {
    $panic();
  }
  const _p$2 = cache.buf[level];
  buf.val = `${buf.val}${_p$2}`;
}
function _M0MPC14json4Json17stringify_2einner(self, escape_slash, indent, replacer) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(0);
  const indent_cache = new _M0TPB5ArrayGsE([], 0);
  const stack = new _M0TPB5ArrayGRPC14json10WriteFrameE([], 0);
  let depth = 0;
  let _tmp$2 = self;
  _L: while (true) {
    const x = _tmp$2;
    if (x === undefined) {
      if (stack.len === 0) {
        break;
      } else {
        const _bind = stack.len - 1 | 0;
        const _x = stack.buf[_bind];
        if (_x.$tag === 0) {
          const _Array = _x;
          const _arr = _Array._0;
          const _i = _Array._1;
          if (_i < _arr.len) {
            if (_i < 0 || _i >= _arr.len) {
              $panic();
            }
            const element = _arr.buf[_i];
            _Array._1 = _i + 1 | 0;
            if (_i > 0) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 44);
              if (indent > 0) {
                _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
              }
            }
            _tmp$2 = element;
            continue;
          } else {
            depth = depth - 1 | 0;
            _M0MPC15array5Array3popGRPC14json10WriteFrameE(stack);
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 93);
            _tmp$2 = undefined;
            continue;
          }
        } else {
          const _Object = _x;
          const _iterator = _Object._0;
          const _first = _Object._1;
          const _bind$2 = _M0MPB4Iter4nextGUsRPC14json4JsonEE(_iterator);
          if (_bind$2 === undefined) {
            depth = depth - 1 | 0;
            _M0MPC15array5Array3popGRPC14json10WriteFrameE(stack);
            if (indent > 0 && !_first) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 125);
            _tmp$2 = undefined;
            continue;
          } else {
            const _Some = _bind$2;
            const _x$2 = _Some;
            const _k = _x$2._0;
            const _v = _x$2._1;
            let v2 = _v;
            if (replacer === undefined) {
            } else {
              const _Some$2 = replacer;
              const _replacer = _Some$2;
              const _func = _replacer.f;
              const _bind$3 = _func(_k, _v);
              if (_bind$3 === undefined) {
                _tmp$2 = undefined;
                continue;
              } else {
                const _Some$3 = _bind$3;
                const _v$2 = _Some$3;
                v2 = _v$2;
              }
            }
            if (!_first) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 44);
            }
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
            _M0FPC14json14write__escaped(buf, _k, escape_slash);
            const _p$2 = "\":";
            buf.val = `${buf.val}${_p$2}`;
            if (indent > 0) {
              _M0IPB13StringBuilderPB6Logger11write__char(buf, 32);
            }
            _Object._1 = false;
            _tmp$2 = v2;
            continue;
          }
        }
      }
    } else {
      const _Some = x;
      const _value = _Some;
      switch (_value.$tag) {
        case 6: {
          const _Object = _value;
          const _members = _Object._0;
          if (_members.size === 0) {
            const _p$2 = "{}";
            buf.val = `${buf.val}${_p$2}`;
          } else {
            depth = depth + 1 | 0;
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 123);
            _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(stack, new _M0DTPC14json10WriteFrame6Object(_M0MPB3Map4iterGsRPC14json4JsonE(_members), true));
          }
          break;
        }
        case 5: {
          const _Array = _value;
          const _arr = _Array._0;
          if (_arr.len === 0) {
            const _p$2 = "[]";
            buf.val = `${buf.val}${_p$2}`;
          } else {
            depth = depth + 1 | 0;
            _M0IPB13StringBuilderPB6Logger11write__char(buf, 91);
            if (indent > 0) {
              _M0FPC14json13write__indent(buf, indent_cache, depth, indent);
            }
            _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(stack, new _M0DTPC14json10WriteFrame5Array(_arr, 0));
          }
          break;
        }
        case 4: {
          const _String = _value;
          const _s = _String._0;
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
          _M0FPC14json14write__escaped(buf, _s, escape_slash);
          _M0IPB13StringBuilderPB6Logger11write__char(buf, 34);
          break;
        }
        case 3: {
          const _Number = _value;
          const _n = _Number._0;
          const _repr = _Number._1;
          if (_repr === undefined) {
            if (!(_n >= _M0FPB18double__min__value && _n <= _M0FPB18double__max__value)) {
              _tmp$2 = _M0MPC14json4Json4JsonGdE(_n);
              continue _L;
            } else {
              _M0MPB13StringBuilder13write__objectGdE(buf, _n);
            }
          } else {
            const _Some$2 = _repr;
            const _r = _Some$2;
            buf.val = `${buf.val}${_r}`;
          }
          break;
        }
        case 1: {
          const _p$2 = "true";
          buf.val = `${buf.val}${_p$2}`;
          break;
        }
        case 2: {
          const _p$3 = "false";
          buf.val = `${buf.val}${_p$3}`;
          break;
        }
        default: {
          const _p$4 = "null";
          buf.val = `${buf.val}${_p$4}`;
        }
      }
      _tmp$2 = undefined;
      continue;
    }
  }
  return buf.val;
}
function _M0IP215Sam_2dHui_2ddot9moon_2dzk2FrPB2Eq5equal(_x_1898, _x_1899) {
  return _M0IP215Sam_2dHui_2ddot9moon_2dzk4U256PB2Eq5equal(_x_1898.v, _x_1899.v);
}
function _M0IP215Sam_2dHui_2ddot9moon_2dzk4U256PB2Eq5equal(_x_1844, _x_1845) {
  return BigInt.asUintN(64, _x_1844.l0) === BigInt.asUintN(64, _x_1845.l0) && BigInt.asUintN(64, _x_1844.l1) === BigInt.asUintN(64, _x_1845.l1) && BigInt.asUintN(64, _x_1844.l2) === BigInt.asUintN(64, _x_1845.l2) && BigInt.asUintN(64, _x_1844.l3) === BigInt.asUintN(64, _x_1845.l3);
}
function _M0IP215Sam_2dHui_2ddot9moon_2dzk4Fq12PB2Eq5equal(_x_1834, _x_1835) {
  return _M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq6PB2Eq5equal(_x_1834.c0, _x_1835.c0) && _M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq6PB2Eq5equal(_x_1834.c1, _x_1835.c1);
}
function _M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq2PB2Eq5equal(_x_1824, _x_1825) {
  return _M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB2Eq5equal(_x_1824.c0, _x_1825.c0) && _M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB2Eq5equal(_x_1824.c1, _x_1825.c1);
}
function _M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB2Eq5equal(_x_1780, _x_1781) {
  return _M0IP215Sam_2dHui_2ddot9moon_2dzk4U256PB2Eq5equal(_x_1780.v, _x_1781.v);
}
function _M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq6PB2Eq5equal(_x_1770, _x_1771) {
  return _M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq2PB2Eq5equal(_x_1770.c0, _x_1771.c0) && _M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq2PB2Eq5equal(_x_1770.c1, _x_1771.c1) && _M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq2PB2Eq5equal(_x_1770.c2, _x_1771.c2);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk11svg__escape(s) {
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < s.length) {
      const ch = i >>> 0 < s.length ? s.charCodeAt(i) : $oob();
      switch (ch) {
        case 38: {
          const _p$2 = "&amp;";
          buf.val = `${buf.val}${_p$2}`;
          break;
        }
        case 60: {
          const _p$3 = "&lt;";
          buf.val = `${buf.val}${_p$3}`;
          break;
        }
        case 62: {
          const _p$4 = "&gt;";
          buf.val = `${buf.val}${_p$4}`;
          break;
        }
        case 34: {
          const _p$5 = "&quot;";
          buf.val = `${buf.val}${_p$5}`;
          break;
        }
        default: {
          _M0IPB13StringBuilderPB6Logger11write__char(buf, ch);
        }
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return buf.val;
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk10short__dec(s, max_len) {
  if (s.length <= max_len) {
    return s;
  } else {
    const head = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, 0, max_len - 6 | 0));
    const tail = _M0MPC16string10StringView9to__owned(_M0MPC16string6String21clamped__view_2einner(s, s.length - 4 | 0, undefined));
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, head);
    const _p$2 = "..";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, tail);
    return _string_builder.val;
  }
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk3adc(a, b, carry) {
  const s1 = BigInt.asUintN(64, a + b);
  const c1 = BigInt.asUintN(64, s1) < BigInt.asUintN(64, a) ? 1n : 0n;
  const s2 = BigInt.asUintN(64, s1 + carry);
  const c2 = BigInt.asUintN(64, s2) < BigInt.asUintN(64, s1) ? 1n : 0n;
  return { _0: s2, _1: BigInt.asUintN(64, c1 + c2) };
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk14mul__u64__wide(a, b) {
  const a_lo = BigInt.asUintN(64, a & _M0FP215Sam_2dHui_2ddot9moon_2dzk14mul__u64__wideN4maskS2348);
  const a_hi = BigInt.asUintN(64, BigInt.asUintN(64, a) >> BigInt(32 & 63));
  const b_lo = BigInt.asUintN(64, b & _M0FP215Sam_2dHui_2ddot9moon_2dzk14mul__u64__wideN4maskS2348);
  const b_hi = BigInt.asUintN(64, BigInt.asUintN(64, b) >> BigInt(32 & 63));
  const p0 = BigInt.asUintN(64, a_lo * b_lo);
  const p1 = BigInt.asUintN(64, a_lo * b_hi);
  const p2 = BigInt.asUintN(64, a_hi * b_lo);
  const p3 = BigInt.asUintN(64, a_hi * b_hi);
  const mid1 = BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, p0) >> BigInt(32 & 63)) + BigInt.asUintN(64, p1 & _M0FP215Sam_2dHui_2ddot9moon_2dzk14mul__u64__wideN4maskS2348)) + BigInt.asUintN(64, p2 & _M0FP215Sam_2dHui_2ddot9moon_2dzk14mul__u64__wideN4maskS2348));
  const lo = BigInt.asUintN(64, BigInt.asUintN(64, p0 & _M0FP215Sam_2dHui_2ddot9moon_2dzk14mul__u64__wideN4maskS2348) | BigInt.asUintN(64, mid1 << BigInt(32 & 63)));
  const hi = BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, p3 + BigInt.asUintN(64, BigInt.asUintN(64, p1) >> BigInt(32 & 63))) + BigInt.asUintN(64, BigInt.asUintN(64, p2) >> BigInt(32 & 63))) + BigInt.asUintN(64, BigInt.asUintN(64, mid1) >> BigInt(32 & 63)));
  return { _0: lo, _1: hi };
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(a, b, c, carry) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk14mul__u64__wide(b, c);
  const _p_lo = _bind._0;
  const _p_hi = _bind._1;
  const s1 = BigInt.asUintN(64, _p_lo + a);
  const c1 = BigInt.asUintN(64, s1) < BigInt.asUintN(64, _p_lo) ? 1n : 0n;
  const s2 = BigInt.asUintN(64, s1 + carry);
  const c2 = BigInt.asUintN(64, s2) < BigInt.asUintN(64, s1) ? 1n : 0n;
  return { _0: s2, _1: BigInt.asUintN(64, BigInt.asUintN(64, _p_hi + c1) + c2) };
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk3sbb(a, b, borrow) {
  const d1 = BigInt.asUintN(64, a - b);
  const b1 = BigInt.asUintN(64, a) < BigInt.asUintN(64, b) ? 1n : 0n;
  const d2 = BigInt.asUintN(64, d1 - borrow);
  const b2 = BigInt.asUintN(64, d1) < BigInt.asUintN(64, borrow) ? 1n : 0n;
  return { _0: d2, _1: BigInt.asUintN(64, b1 + b2) };
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611sub__borrow(self, other) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk3sbb(self.l0, other.l0, 0n);
  const _l0 = _bind._0;
  const _b0 = _bind._1;
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3sbb(self.l1, other.l1, _b0);
  const _l1 = _bind$2._0;
  const _b1 = _bind$2._1;
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3sbb(self.l2, other.l2, _b1);
  const _l2 = _bind$3._0;
  const _b2 = _bind$3._1;
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3sbb(self.l3, other.l3, _b2);
  const _l3 = _bind$4._0;
  const _b3 = _bind$4._1;
  return { _0: _b3, _1: new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(_l0, _l1, _l2, _l3) };
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk12mont__reduce(t, m, inv) {
  let t0 = 0 >>> 0 < t.length ? t[0] : $oob();
  let t1 = 1 >>> 0 < t.length ? t[1] : $oob();
  let t2 = 2 >>> 0 < t.length ? t[2] : $oob();
  let t3 = 3 >>> 0 < t.length ? t[3] : $oob();
  let t4 = 4 >>> 0 < t.length ? t[4] : $oob();
  let t5 = 5 >>> 0 < t.length ? t[5] : $oob();
  let t6 = 6 >>> 0 < t.length ? t[6] : $oob();
  let t7 = 7 >>> 0 < t.length ? t[7] : $oob();
  const k0 = BigInt.asUintN(64, t0 * inv);
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t0, k0, m.l0, 0n);
  const _c = _bind._1;
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t1, k0, m.l1, _c);
  const _nt1 = _bind$2._0;
  const _c$2 = _bind$2._1;
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t2, k0, m.l2, _c$2);
  const _nt2 = _bind$3._0;
  const _c$3 = _bind$3._1;
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t3, k0, m.l3, _c$3);
  const _nt3 = _bind$4._0;
  const _c$4 = _bind$4._1;
  const _bind$5 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3adc(t4, _c$4, 0n);
  const _nt4 = _bind$5._0;
  const _c4 = _bind$5._1;
  t1 = _nt1;
  t2 = _nt2;
  t3 = _nt3;
  t4 = _nt4;
  const k1 = BigInt.asUintN(64, t1 * inv);
  const _bind$6 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t1, k1, m.l0, 0n);
  const _c$5 = _bind$6._1;
  const _bind$7 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t2, k1, m.l1, _c$5);
  const _nt2$2 = _bind$7._0;
  const _c$6 = _bind$7._1;
  const _bind$8 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t3, k1, m.l2, _c$6);
  const _nt3$2 = _bind$8._0;
  const _c$7 = _bind$8._1;
  const _bind$9 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t4, k1, m.l3, _c$7);
  const _nt4$2 = _bind$9._0;
  const _c$8 = _bind$9._1;
  const _bind$10 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3adc(t5, _c$8, _c4);
  const _nt5 = _bind$10._0;
  const _c5 = _bind$10._1;
  t2 = _nt2$2;
  t3 = _nt3$2;
  t4 = _nt4$2;
  t5 = _nt5;
  const k2 = BigInt.asUintN(64, t2 * inv);
  const _bind$11 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t2, k2, m.l0, 0n);
  const _c$9 = _bind$11._1;
  const _bind$12 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t3, k2, m.l1, _c$9);
  const _nt3$3 = _bind$12._0;
  const _c$10 = _bind$12._1;
  const _bind$13 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t4, k2, m.l2, _c$10);
  const _nt4$3 = _bind$13._0;
  const _c$11 = _bind$13._1;
  const _bind$14 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t5, k2, m.l3, _c$11);
  const _nt5$2 = _bind$14._0;
  const _c$12 = _bind$14._1;
  const _bind$15 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3adc(t6, _c$12, _c5);
  const _nt6 = _bind$15._0;
  const _c6 = _bind$15._1;
  t3 = _nt3$3;
  t4 = _nt4$3;
  t5 = _nt5$2;
  t6 = _nt6;
  const k3 = BigInt.asUintN(64, t3 * inv);
  const _bind$16 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t3, k3, m.l0, 0n);
  const _c$13 = _bind$16._1;
  const _bind$17 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t4, k3, m.l1, _c$13);
  const _nt4$4 = _bind$17._0;
  const _c$14 = _bind$17._1;
  const _bind$18 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t5, k3, m.l2, _c$14);
  const _nt5$3 = _bind$18._0;
  const _c$15 = _bind$18._1;
  const _bind$19 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(t6, k3, m.l3, _c$15);
  const _nt6$2 = _bind$19._0;
  const _c$16 = _bind$19._1;
  const _bind$20 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3adc(t7, _c$16, _c6);
  const _nt7 = _bind$20._0;
  t4 = _nt4$4;
  t5 = _nt5$3;
  t6 = _nt6$2;
  t7 = _nt7;
  t0 = t4;
  const res = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(t0, t5, t6, t7);
  const _bind$21 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611sub__borrow(res, m);
  const _borrow = _bind$21._0;
  const _sub = _bind$21._1;
  return BigInt.asUintN(64, _borrow) === BigInt.asUintN(64, 0n) ? _sub : res;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569mul__wide(self, other) {
  const r = $make_array_len_and_init(8, 0n);
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(0n, self.l0, other.l0, 0n);
  const _r0 = _bind._0;
  const _c = _bind._1;
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(0n, self.l0, other.l1, _c);
  const _r1 = _bind$2._0;
  const _c$2 = _bind$2._1;
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(0n, self.l0, other.l2, _c$2);
  const _r2 = _bind$3._0;
  const _c$3 = _bind$3._1;
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(0n, self.l0, other.l3, _c$3);
  const _r3 = _bind$4._0;
  const _c$4 = _bind$4._1;
  if (0 >>> 0 < r.length) {
    r[0] = _r0;
  } else {
    $oob();
  }
  if (1 >>> 0 < r.length) {
    r[1] = _r1;
  } else {
    $oob();
  }
  if (2 >>> 0 < r.length) {
    r[2] = _r2;
  } else {
    $oob();
  }
  if (3 >>> 0 < r.length) {
    r[3] = _r3;
  } else {
    $oob();
  }
  if (4 >>> 0 < r.length) {
    r[4] = _c$4;
  } else {
    $oob();
  }
  const _bind$5 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(1 >>> 0 < r.length ? r[1] : $oob(), self.l1, other.l0, 0n);
  const _r1$2 = _bind$5._0;
  const _c$5 = _bind$5._1;
  const _bind$6 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(2 >>> 0 < r.length ? r[2] : $oob(), self.l1, other.l1, _c$5);
  const _r2$2 = _bind$6._0;
  const _c$6 = _bind$6._1;
  const _bind$7 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(3 >>> 0 < r.length ? r[3] : $oob(), self.l1, other.l2, _c$6);
  const _r3$2 = _bind$7._0;
  const _c$7 = _bind$7._1;
  const _bind$8 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(4 >>> 0 < r.length ? r[4] : $oob(), self.l1, other.l3, _c$7);
  const _r4 = _bind$8._0;
  const _c$8 = _bind$8._1;
  if (1 >>> 0 < r.length) {
    r[1] = _r1$2;
  } else {
    $oob();
  }
  if (2 >>> 0 < r.length) {
    r[2] = _r2$2;
  } else {
    $oob();
  }
  if (3 >>> 0 < r.length) {
    r[3] = _r3$2;
  } else {
    $oob();
  }
  if (4 >>> 0 < r.length) {
    r[4] = _r4;
  } else {
    $oob();
  }
  if (5 >>> 0 < r.length) {
    r[5] = _c$8;
  } else {
    $oob();
  }
  const _bind$9 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(2 >>> 0 < r.length ? r[2] : $oob(), self.l2, other.l0, 0n);
  const _r2$3 = _bind$9._0;
  const _c$9 = _bind$9._1;
  const _bind$10 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(3 >>> 0 < r.length ? r[3] : $oob(), self.l2, other.l1, _c$9);
  const _r3$3 = _bind$10._0;
  const _c$10 = _bind$10._1;
  const _bind$11 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(4 >>> 0 < r.length ? r[4] : $oob(), self.l2, other.l2, _c$10);
  const _r4$2 = _bind$11._0;
  const _c$11 = _bind$11._1;
  const _bind$12 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(5 >>> 0 < r.length ? r[5] : $oob(), self.l2, other.l3, _c$11);
  const _r5 = _bind$12._0;
  const _c$12 = _bind$12._1;
  if (2 >>> 0 < r.length) {
    r[2] = _r2$3;
  } else {
    $oob();
  }
  if (3 >>> 0 < r.length) {
    r[3] = _r3$3;
  } else {
    $oob();
  }
  if (4 >>> 0 < r.length) {
    r[4] = _r4$2;
  } else {
    $oob();
  }
  if (5 >>> 0 < r.length) {
    r[5] = _r5;
  } else {
    $oob();
  }
  if (6 >>> 0 < r.length) {
    r[6] = _c$12;
  } else {
    $oob();
  }
  const _bind$13 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(3 >>> 0 < r.length ? r[3] : $oob(), self.l3, other.l0, 0n);
  const _r3$4 = _bind$13._0;
  const _c$13 = _bind$13._1;
  const _bind$14 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(4 >>> 0 < r.length ? r[4] : $oob(), self.l3, other.l1, _c$13);
  const _r4$3 = _bind$14._0;
  const _c$14 = _bind$14._1;
  const _bind$15 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(5 >>> 0 < r.length ? r[5] : $oob(), self.l3, other.l2, _c$14);
  const _r5$2 = _bind$15._0;
  const _c$15 = _bind$15._1;
  const _bind$16 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(6 >>> 0 < r.length ? r[6] : $oob(), self.l3, other.l3, _c$15);
  const _r6 = _bind$16._0;
  const _c$16 = _bind$16._1;
  if (3 >>> 0 < r.length) {
    r[3] = _r3$4;
  } else {
    $oob();
  }
  if (4 >>> 0 < r.length) {
    r[4] = _r4$3;
  } else {
    $oob();
  }
  if (5 >>> 0 < r.length) {
    r[5] = _r5$2;
  } else {
    $oob();
  }
  if (6 >>> 0 < r.length) {
    r[6] = _r6;
  } else {
    $oob();
  }
  if (7 >>> 0 < r.length) {
    r[7] = _c$16;
  } else {
    $oob();
  }
  return r;
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk9mont__mul(a, b, m, inv) {
  const t = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569mul__wide(a, b);
  return _M0FP215Sam_2dHui_2ddot9moon_2dzk12mont__reduce(t, m, inv);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(self, other) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_M0FP215Sam_2dHui_2ddot9moon_2dzk9mont__mul(self.v, other.v, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus, _M0FP215Sam_2dHui_2ddot9moon_2dzk7fr__inv));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8to__u256(self) {
  return _M0FP215Sam_2dHui_2ddot9moon_2dzk9mont__mul(self.v, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563oneN6recordS2526, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus, _M0FP215Sam_2dHui_2ddot9moon_2dzk7fr__inv);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25612div__rem__10(self) {
  const chunks = [BigInt.asUintN(64, BigInt.asUintN(64, self.l3) >> BigInt(32 & 63)), BigInt.asUintN(64, self.l3 & 4294967295n), BigInt.asUintN(64, BigInt.asUintN(64, self.l2) >> BigInt(32 & 63)), BigInt.asUintN(64, self.l2 & 4294967295n), BigInt.asUintN(64, BigInt.asUintN(64, self.l1) >> BigInt(32 & 63)), BigInt.asUintN(64, self.l1 & 4294967295n), BigInt.asUintN(64, BigInt.asUintN(64, self.l0) >> BigInt(32 & 63)), BigInt.asUintN(64, self.l0 & 4294967295n)];
  const q = $make_array_len_and_init(8, 0n);
  let rem = 0n;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < 8) {
      const cur = BigInt.asUintN(64, BigInt.asUintN(64, rem << BigInt(32 & 63)) | (i >>> 0 < chunks.length ? chunks[i] : $oob()));
      if (10n === 0n) {
        $panic();
      }
      if (i >>> 0 < q.length) {
        q[i] = BigInt.asUintN(64, BigInt.asUintN(64, cur) / BigInt.asUintN(64, 10n));
      } else {
        $oob();
      }
      if (10n === 0n) {
        $panic();
      }
      rem = BigInt.asUintN(64, BigInt.asUintN(64, cur) % BigInt.asUintN(64, 10n));
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind = BigInt.asUintN(64, BigInt.asUintN(64, (0 >>> 0 < q.length ? q[0] : $oob()) << BigInt(32 & 63)) | (1 >>> 0 < q.length ? q[1] : $oob()));
  const _bind$2 = BigInt.asUintN(64, BigInt.asUintN(64, (2 >>> 0 < q.length ? q[2] : $oob()) << BigInt(32 & 63)) | (3 >>> 0 < q.length ? q[3] : $oob()));
  const _bind$3 = BigInt.asUintN(64, BigInt.asUintN(64, (4 >>> 0 < q.length ? q[4] : $oob()) << BigInt(32 & 63)) | (5 >>> 0 < q.length ? q[5] : $oob()));
  const _bind$4 = BigInt.asUintN(64, BigInt.asUintN(64, (6 >>> 0 < q.length ? q[6] : $oob()) << BigInt(32 & 63)) | (7 >>> 0 < q.length ? q[7] : $oob()));
  const res = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(_bind$4, _bind$3, _bind$2, _bind);
  return { _0: res, _1: rem };
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611to__decimal(self) {
  if (BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, self.l0 | self.l1) | self.l2) | self.l3)) === BigInt.asUintN(64, 0n)) {
    return "0";
  }
  const digits = new _M0TPB5ArrayGcE([], 0);
  let cur = self;
  while (true) {
    const _p$2 = cur;
    if (!(BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, _p$2.l0 | _p$2.l1) | _p$2.l2) | _p$2.l3)) === BigInt.asUintN(64, 0n))) {
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25612div__rem__10(cur);
      const _q = _bind._0;
      const _rem = _bind._1;
      _M0MPC15array5Array4pushGcE(digits, 48 + (Number(BigInt.asIntN(32, _rem)) | 0) | 0);
      cur = _q;
      continue;
    } else {
      break;
    }
  }
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  let _tmp$2 = digits.len - 1 | 0;
  while (true) {
    const i = _tmp$2;
    if (i >= 0) {
      if (i < 0 || i >= digits.len) {
        $panic();
      }
      _M0IPB13StringBuilderPB6Logger11write__char(buf, digits.buf[i]);
      _tmp$2 = i - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return buf.val;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr11to__decimal(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611to__decimal(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8to__u256(self));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25610add__carry(self, other) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk3adc(self.l0, other.l0, 0n);
  const _l0 = _bind._0;
  const _c0 = _bind._1;
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3adc(self.l1, other.l1, _c0);
  const _l1 = _bind$2._0;
  const _c1 = _bind$2._1;
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3adc(self.l2, other.l2, _c1);
  const _l2 = _bind$3._0;
  const _c2 = _bind$3._1;
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3adc(self.l3, other.l3, _c2);
  const _l3 = _bind$4._0;
  const _c3 = _bind$4._1;
  return { _0: new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(_l0, _l1, _l2, _l3), _1: _c3 };
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(self, other) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25610add__carry(self.v, other.v);
  const _sum = _bind._0;
  const _bind$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611sub__borrow(_sum, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus);
  const _borrow = _bind$2._0;
  const _sub = _bind$2._1;
  return BigInt.asUintN(64, _borrow) === BigInt.asUintN(64, 0n) ? new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_sub) : new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_sum);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2564zeroN6recordS2573);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4eval(self, witness) {
  let acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero();
  const _bind = self.terms;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$2) {
      const t = _bind$3[_];
      const _tmp$3 = acc;
      const _tmp$4 = t._1;
      const _bind$4 = t._0;
      if (_bind$4 < 0 || _bind$4 >= witness.len) {
        $panic();
      }
      acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(_tmp$3, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(_tmp$4, witness.buf[_bind$4]));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return acc;
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk25render__r1cs__svg_2einner(r1cs, witness) {
  const max_gates = r1cs.constraints.len > 14 ? 14 : r1cs.constraints.len;
  const height = (72 + (Math.imul(max_gates, 34) | 0) | 0) + 64 | 0;
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$2 = "<svg class=\"moon-zk-r1cs\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 ";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, 820);
  const _p$3 = " ";
  _string_builder.val = `${_string_builder.val}${_p$3}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, height);
  const _p$4 = "\" width=\"";
  _string_builder.val = `${_string_builder.val}${_p$4}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, 820);
  const _p$5 = "\" height=\"";
  _string_builder.val = `${_string_builder.val}${_p$5}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, height);
  const _p$6 = "\">";
  _string_builder.val = `${_string_builder.val}${_p$6}`;
  const _p$7 = _string_builder.val;
  buf.val = `${buf.val}${_p$7}`;
  const _p$8 = "<defs><linearGradient id=\"zkBg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\"><stop offset=\"0%\" stop-color=\"#0b1220\"/><stop offset=\"100%\" stop-color=\"#131c31\"/></linearGradient></defs>";
  buf.val = `${buf.val}${_p$8}`;
  const _p$9 = "<rect width=\"100%\" height=\"100%\" rx=\"12\" fill=\"url(#zkBg)\"/>";
  buf.val = `${buf.val}${_p$9}`;
  const _string_builder$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$10 = "<text x=\"24\" y=\"32\" fill=\"#f8fafc\" font-family=\"ui-monospace,SFMono-Regular,Menlo,monospace\" font-size=\"16\" font-weight=\"700\">R1CS Circuit: ";
  _string_builder$2.val = `${_string_builder$2.val}${_p$10}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$2, _M0FP215Sam_2dHui_2ddot9moon_2dzk11svg__escape(r1cs.name));
  const _p$11 = "</text>";
  _string_builder$2.val = `${_string_builder$2.val}${_p$11}`;
  const _p$12 = _string_builder$2.val;
  buf.val = `${buf.val}${_p$12}`;
  const _string_builder$3 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$13 = "<text x=\"24\" y=\"54\" fill=\"#94a3b8\" font-family=\"ui-monospace,SFMono-Regular,Menlo,monospace\" font-size=\"12\">wires=";
  _string_builder$3.val = `${_string_builder$3.val}${_p$13}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$3, r1cs.num_wires);
  const _p$14 = " (public=";
  _string_builder$3.val = `${_string_builder$3.val}${_p$14}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$3, r1cs.num_public);
  const _p$15 = ", private=";
  _string_builder$3.val = `${_string_builder$3.val}${_p$15}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$3, (r1cs.num_wires - r1cs.num_public | 0) - 1 | 0);
  const _p$16 = ") | constraints=";
  _string_builder$3.val = `${_string_builder$3.val}${_p$16}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$3, r1cs.constraints.len);
  const _p$17 = "</text>";
  _string_builder$3.val = `${_string_builder$3.val}${_p$17}`;
  const _p$18 = _string_builder$3.val;
  buf.val = `${buf.val}${_p$18}`;
  const _string_builder$4 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$19 = "<text x=\"24\" y=\"";
  _string_builder$4.val = `${_string_builder$4.val}${_p$19}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$4, 76);
  const _p$20 = "\" fill=\"#38bdf8\" font-family=\"ui-monospace,monospace\" font-size=\"11\" font-weight=\"700\">GATE</text>";
  _string_builder$4.val = `${_string_builder$4.val}${_p$20}`;
  const _p$21 = _string_builder$4.val;
  buf.val = `${buf.val}${_p$21}`;
  const _string_builder$5 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$22 = "<text x=\"165\" y=\"";
  _string_builder$5.val = `${_string_builder$5.val}${_p$22}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$5, 76);
  const _p$23 = "\" fill=\"#a78bfa\" font-family=\"ui-monospace,monospace\" font-size=\"11\" font-weight=\"700\">A(w)</text>";
  _string_builder$5.val = `${_string_builder$5.val}${_p$23}`;
  const _p$24 = _string_builder$5.val;
  buf.val = `${buf.val}${_p$24}`;
  const _string_builder$6 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$25 = "<text x=\"375\" y=\"";
  _string_builder$6.val = `${_string_builder$6.val}${_p$25}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$6, 76);
  const _p$26 = "\" fill=\"#f472b6\" font-family=\"ui-monospace,monospace\" font-size=\"11\" font-weight=\"700\">B(w)</text>";
  _string_builder$6.val = `${_string_builder$6.val}${_p$26}`;
  const _p$27 = _string_builder$6.val;
  buf.val = `${buf.val}${_p$27}`;
  const _string_builder$7 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$28 = "<text x=\"585\" y=\"";
  _string_builder$7.val = `${_string_builder$7.val}${_p$28}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$7, 76);
  const _p$29 = "\" fill=\"#34d399\" font-family=\"ui-monospace,monospace\" font-size=\"11\" font-weight=\"700\">C(w)</text>";
  _string_builder$7.val = `${_string_builder$7.val}${_p$29}`;
  const _p$30 = _string_builder$7.val;
  buf.val = `${buf.val}${_p$30}`;
  const _string_builder$8 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$31 = "<text x=\"755\" y=\"";
  _string_builder$8.val = `${_string_builder$8.val}${_p$31}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$8, 76);
  const _p$32 = "\" fill=\"#fbbf24\" font-family=\"ui-monospace,monospace\" font-size=\"11\" font-weight=\"700\">CHECK</text>";
  _string_builder$8.val = `${_string_builder$8.val}${_p$32}`;
  const _p$33 = _string_builder$8.val;
  buf.val = `${buf.val}${_p$33}`;
  const _bind = [];
  const seen_wires = _M0MPB3Map3MapGibE(new _M0TPB9ArrayViewGUibEE(_bind, 0, 0), undefined);
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < max_gates) {
      const _bind$2 = r1cs.constraints;
      if (i < 0 || i >= _bind$2.len) {
        $panic();
      }
      const con = _bind$2.buf[i];
      const _bind$3 = con.a.terms;
      const _bind$4 = _bind$3.len;
      const _bind$5 = _bind$3.buf;
      let _tmp$3 = 0;
      while (true) {
        const _ = _tmp$3;
        if (_ < _bind$4) {
          const t = _bind$5[_];
          _M0MPB3Map3setGibE(seen_wires, t._0, true);
          _tmp$3 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$6 = con.b.terms;
      const _bind$7 = _bind$6.len;
      const _bind$8 = _bind$6.buf;
      let _tmp$4 = 0;
      while (true) {
        const _ = _tmp$4;
        if (_ < _bind$7) {
          const t = _bind$8[_];
          _M0MPB3Map3setGibE(seen_wires, t._0, true);
          _tmp$4 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$9 = con.c.terms;
      const _bind$10 = _bind$9.len;
      const _bind$11 = _bind$9.buf;
      let _tmp$5 = 0;
      while (true) {
        const _ = _tmp$5;
        if (_ < _bind$10) {
          const t = _bind$11[_];
          _M0MPB3Map3setGibE(seen_wires, t._0, true);
          _tmp$5 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const y = 90 + (Math.imul(i, 34) | 0) | 0;
      const _string_builder$9 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$34 = "<rect x=\"18\" y=\"";
      _string_builder$9.val = `${_string_builder$9.val}${_p$34}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$9, y);
      const _p$35 = "\" width=\"784\" height=\"28\" rx=\"6\" fill=\"#1e293b\" stroke=\"#334155\" stroke-width=\"1\"/>";
      _string_builder$9.val = `${_string_builder$9.val}${_p$35}`;
      const _p$36 = _string_builder$9.val;
      buf.val = `${buf.val}${_p$36}`;
      const _string_builder$10 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$37 = "<text x=\"26\" y=\"";
      _string_builder$10.val = `${_string_builder$10.val}${_p$37}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$10, y + 18 | 0);
      const _p$38 = "\" fill=\"#e2e8f0\" font-family=\"ui-monospace,monospace\" font-size=\"11\">#";
      _string_builder$10.val = `${_string_builder$10.val}${_p$38}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$10, i);
      const _p$39 = " ";
      _string_builder$10.val = `${_string_builder$10.val}${_p$39}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$10, _M0FP215Sam_2dHui_2ddot9moon_2dzk11svg__escape(_M0FP215Sam_2dHui_2ddot9moon_2dzk10short__dec(con.label, 14)));
      const _p$40 = "</text>";
      _string_builder$10.val = `${_string_builder$10.val}${_p$40}`;
      const _p$41 = _string_builder$10.val;
      buf.val = `${buf.val}${_p$41}`;
      let a_txt;
      let b_txt;
      let c_txt;
      let ok_txt;
      let ok_col;
      _L: {
        if (witness === undefined) {
          const _string_builder$11 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
          _M0MPB13StringBuilder13write__objectGiE(_string_builder$11, con.a.terms.len);
          const _p$42 = " terms";
          _string_builder$11.val = `${_string_builder$11.val}${_p$42}`;
          const _tmp$6 = _string_builder$11.val;
          const _string_builder$12 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
          _M0MPB13StringBuilder13write__objectGiE(_string_builder$12, con.b.terms.len);
          const _p$43 = " terms";
          _string_builder$12.val = `${_string_builder$12.val}${_p$43}`;
          const _tmp$7 = _string_builder$12.val;
          const _string_builder$13 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
          _M0MPB13StringBuilder13write__objectGiE(_string_builder$13, con.c.terms.len);
          const _p$44 = " terms";
          _string_builder$13.val = `${_string_builder$13.val}${_p$44}`;
          a_txt = _tmp$6;
          b_txt = _tmp$7;
          c_txt = _string_builder$13.val;
          ok_txt = "R1CS";
          ok_col = "#64748b";
          break _L;
        } else {
          const _Some = witness;
          const _w = _Some;
          const av = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4eval(con.a, _w);
          const bv = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4eval(con.b, _w);
          const cv = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4eval(con.c, _w);
          const ok = _M0IP215Sam_2dHui_2ddot9moon_2dzk2FrPB2Eq5equal(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(av, bv), cv);
          a_txt = _M0FP215Sam_2dHui_2ddot9moon_2dzk10short__dec(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr11to__decimal(av), 18);
          b_txt = _M0FP215Sam_2dHui_2ddot9moon_2dzk10short__dec(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr11to__decimal(bv), 18);
          c_txt = _M0FP215Sam_2dHui_2ddot9moon_2dzk10short__dec(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr11to__decimal(cv), 18);
          ok_txt = ok ? "PASS" : "FAIL";
          ok_col = ok ? "#22c55e" : "#ef4444";
          break _L;
        }
      }
      const _string_builder$11 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$42 = "<text x=\"165\" y=\"";
      _string_builder$11.val = `${_string_builder$11.val}${_p$42}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$11, y + 18 | 0);
      const _p$43 = "\" fill=\"#c4b5fd\" font-family=\"ui-monospace,monospace\" font-size=\"11\">";
      _string_builder$11.val = `${_string_builder$11.val}${_p$43}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$11, _M0FP215Sam_2dHui_2ddot9moon_2dzk11svg__escape(a_txt));
      const _p$44 = "</text>";
      _string_builder$11.val = `${_string_builder$11.val}${_p$44}`;
      const _p$45 = _string_builder$11.val;
      buf.val = `${buf.val}${_p$45}`;
      const _string_builder$12 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$46 = "<text x=\"345\" y=\"";
      _string_builder$12.val = `${_string_builder$12.val}${_p$46}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$12, y + 18 | 0);
      const _p$47 = "\" fill=\"#64748b\" font-family=\"ui-monospace,monospace\" font-size=\"12\">*</text>";
      _string_builder$12.val = `${_string_builder$12.val}${_p$47}`;
      const _p$48 = _string_builder$12.val;
      buf.val = `${buf.val}${_p$48}`;
      const _string_builder$13 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$49 = "<text x=\"375\" y=\"";
      _string_builder$13.val = `${_string_builder$13.val}${_p$49}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$13, y + 18 | 0);
      const _p$50 = "\" fill=\"#f9a8d4\" font-family=\"ui-monospace,monospace\" font-size=\"11\">";
      _string_builder$13.val = `${_string_builder$13.val}${_p$50}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$13, _M0FP215Sam_2dHui_2ddot9moon_2dzk11svg__escape(b_txt));
      const _p$51 = "</text>";
      _string_builder$13.val = `${_string_builder$13.val}${_p$51}`;
      const _p$52 = _string_builder$13.val;
      buf.val = `${buf.val}${_p$52}`;
      const _string_builder$14 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$53 = "<text x=\"555\" y=\"";
      _string_builder$14.val = `${_string_builder$14.val}${_p$53}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$14, y + 18 | 0);
      const _p$54 = "\" fill=\"#64748b\" font-family=\"ui-monospace,monospace\" font-size=\"12\">=</text>";
      _string_builder$14.val = `${_string_builder$14.val}${_p$54}`;
      const _p$55 = _string_builder$14.val;
      buf.val = `${buf.val}${_p$55}`;
      const _string_builder$15 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$56 = "<text x=\"585\" y=\"";
      _string_builder$15.val = `${_string_builder$15.val}${_p$56}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$15, y + 18 | 0);
      const _p$57 = "\" fill=\"#6ee7b7\" font-family=\"ui-monospace,monospace\" font-size=\"11\">";
      _string_builder$15.val = `${_string_builder$15.val}${_p$57}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$15, _M0FP215Sam_2dHui_2ddot9moon_2dzk11svg__escape(c_txt));
      const _p$58 = "</text>";
      _string_builder$15.val = `${_string_builder$15.val}${_p$58}`;
      const _p$59 = _string_builder$15.val;
      buf.val = `${buf.val}${_p$59}`;
      const _string_builder$16 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$60 = "<rect x=\"745\" y=\"";
      _string_builder$16.val = `${_string_builder$16.val}${_p$60}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$16, y + 5 | 0);
      const _p$61 = "\" width=\"48\" height=\"18\" rx=\"9\" fill=\"";
      _string_builder$16.val = `${_string_builder$16.val}${_p$61}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$16, ok_col);
      const _p$62 = "\"/>";
      _string_builder$16.val = `${_string_builder$16.val}${_p$62}`;
      const _p$63 = _string_builder$16.val;
      buf.val = `${buf.val}${_p$63}`;
      const _string_builder$17 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$64 = "<text x=\"769\" y=\"";
      _string_builder$17.val = `${_string_builder$17.val}${_p$64}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$17, y + 18 | 0);
      const _p$65 = "\" text-anchor=\"middle\" fill=\"#0f172a\" font-family=\"ui-monospace,monospace\" font-size=\"10\" font-weight=\"700\">";
      _string_builder$17.val = `${_string_builder$17.val}${_p$65}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$17, ok_txt);
      const _p$66 = "</text>";
      _string_builder$17.val = `${_string_builder$17.val}${_p$66}`;
      const _p$67 = _string_builder$17.val;
      buf.val = `${buf.val}${_p$67}`;
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const foot_y = 98 + (Math.imul(max_gates, 34) | 0) | 0;
  let extra;
  if (r1cs.constraints.len > max_gates) {
    const _string_builder$9 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$34 = " (+ ";
    _string_builder$9.val = `${_string_builder$9.val}${_p$34}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder$9, r1cs.constraints.len - max_gates | 0);
    const _p$35 = " more gates)";
    _string_builder$9.val = `${_string_builder$9.val}${_p$35}`;
    extra = _string_builder$9.val;
  } else {
    extra = "";
  }
  const _string_builder$9 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$34 = "<text x=\"24\" y=\"";
  _string_builder$9.val = `${_string_builder$9.val}${_p$34}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$9, foot_y);
  const _p$35 = "\" fill=\"#94a3b8\" font-family=\"ui-monospace,monospace\" font-size=\"11\">active wires shown=";
  _string_builder$9.val = `${_string_builder$9.val}${_p$35}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$9, seen_wires.size);
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$9, extra);
  const _p$36 = " | BN254 F_r</text>";
  _string_builder$9.val = `${_string_builder$9.val}${_p$36}`;
  const _p$37 = _string_builder$9.val;
  buf.val = `${buf.val}${_p$37}`;
  const _p$38 = "</svg>";
  buf.val = `${buf.val}${_p$38}`;
  return buf.val;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8to__u256(self) {
  return _M0FP215Sam_2dHui_2ddot9moon_2dzk9mont__mul(self.v, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563oneN6recordS2526, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp__modulus, _M0FP215Sam_2dHui_2ddot9moon_2dzk7fp__inv);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp11to__decimal(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611to__decimal(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8to__u256(self));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__pairing__svg(circuit_name, num_constraints, num_wires, num_public, verified, proof) {
  const status_text = verified ? "VERIFIED (PASS)" : "REJECTED (FAIL)";
  const status_bg = verified ? "#14532d" : "#7f1d1d";
  const status_fg = verified ? "#4ade80" : "#f87171";
  const eq_sym = verified ? "= 1_GT" : "!= 1_GT";
  const pa_short = _M0FP215Sam_2dHui_2ddot9moon_2dzk10short__dec(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp11to__decimal(proof.a.x), 20);
  const pb_short = _M0FP215Sam_2dHui_2ddot9moon_2dzk10short__dec(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp11to__decimal(proof.b.x.c0), 20);
  const pc_short = _M0FP215Sam_2dHui_2ddot9moon_2dzk10short__dec(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp11to__decimal(proof.c.x), 20);
  const buf = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$2 = "<svg class=\"moon-zk-pairing\" xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 820 230\" width=\"820\" height=\"230\">";
  buf.val = `${buf.val}${_p$2}`;
  const _p$3 = "<rect width=\"100%\" height=\"100%\" rx=\"12\" fill=\"#0f172a\" stroke=\"#1e293b\" stroke-width=\"2\"/>";
  buf.val = `${buf.val}${_p$3}`;
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$4 = "<text x=\"24\" y=\"34\" fill=\"#f8fafc\" font-family=\"ui-monospace,monospace\" font-size=\"16\" font-weight=\"700\">Groth16 BN254 Pairing Verification: ";
  _string_builder.val = `${_string_builder.val}${_p$4}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0FP215Sam_2dHui_2ddot9moon_2dzk11svg__escape(circuit_name));
  const _p$5 = "</text>";
  _string_builder.val = `${_string_builder.val}${_p$5}`;
  const _p$6 = _string_builder.val;
  buf.val = `${buf.val}${_p$6}`;
  const _string_builder$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$7 = "<rect x=\"620\" y=\"14\" width=\"176\" height=\"30\" rx=\"15\" fill=\"";
  _string_builder$2.val = `${_string_builder$2.val}${_p$7}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$2, status_bg);
  const _p$8 = "\" stroke=\"";
  _string_builder$2.val = `${_string_builder$2.val}${_p$8}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$2, status_fg);
  const _p$9 = "\"/>";
  _string_builder$2.val = `${_string_builder$2.val}${_p$9}`;
  const _p$10 = _string_builder$2.val;
  buf.val = `${buf.val}${_p$10}`;
  const _string_builder$3 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$11 = "<text x=\"708\" y=\"34\" text-anchor=\"middle\" fill=\"";
  _string_builder$3.val = `${_string_builder$3.val}${_p$11}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$3, status_fg);
  const _p$12 = "\" font-family=\"ui-monospace,monospace\" font-size=\"12\" font-weight=\"700\">";
  _string_builder$3.val = `${_string_builder$3.val}${_p$12}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$3, status_text);
  const _p$13 = "</text>";
  _string_builder$3.val = `${_string_builder$3.val}${_p$13}`;
  const _p$14 = _string_builder$3.val;
  buf.val = `${buf.val}${_p$14}`;
  const _string_builder$4 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$15 = "A.x=";
  _string_builder$4.val = `${_string_builder$4.val}${_p$15}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$4, pa_short);
  const _tmp$2 = { _0: "e(-pi_a, pi_b)", _1: _string_builder$4.val, _2: "#38bdf8" };
  const _string_builder$5 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$16 = "public=";
  _string_builder$5.val = `${_string_builder$5.val}${_p$16}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$5, num_public);
  const _tmp$3 = { _0: "e(vk_x, gamma_2)", _1: _string_builder$5.val, _2: "#34d399" };
  const _string_builder$6 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$17 = "C.x=";
  _string_builder$6.val = `${_string_builder$6.val}${_p$17}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$6, pc_short);
  let terms_buf = [_tmp$2, _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__pairing__svgN5tupleS2652, _tmp$3, { _0: "e(pi_c, delta_2)", _1: _string_builder$6.val, _2: "#f472b6" }];
  let terms_len = 4;
  let _tmp$4 = 0;
  while (true) {
    const i = _tmp$4;
    if (i < 4) {
      const x = 24 + (Math.imul(i, 194) | 0) | 0;
      if (i < 0 || i >= terms_len) {
        $panic();
      }
      const _bind = terms_buf[i];
      const _title = _bind._0;
      const _sub = _bind._1;
      const _col = _bind._2;
      const _string_builder$7 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$18 = "<rect x=\"";
      _string_builder$7.val = `${_string_builder$7.val}${_p$18}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$7, x);
      const _p$19 = "\" y=\"64\" width=\"180\" height=\"76\" rx=\"8\" fill=\"#1e293b\" stroke=\"";
      _string_builder$7.val = `${_string_builder$7.val}${_p$19}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$7, _col);
      const _p$20 = "\" stroke-width=\"1.5\"/>";
      _string_builder$7.val = `${_string_builder$7.val}${_p$20}`;
      const _p$21 = _string_builder$7.val;
      buf.val = `${buf.val}${_p$21}`;
      const _string_builder$8 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$22 = "<text x=\"";
      _string_builder$8.val = `${_string_builder$8.val}${_p$22}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$8, x + 90 | 0);
      const _p$23 = "\" y=\"92\" text-anchor=\"middle\" fill=\"";
      _string_builder$8.val = `${_string_builder$8.val}${_p$23}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$8, _col);
      const _p$24 = "\" font-family=\"ui-monospace,monospace\" font-size=\"12\" font-weight=\"700\">";
      _string_builder$8.val = `${_string_builder$8.val}${_p$24}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$8, _title);
      const _p$25 = "</text>";
      _string_builder$8.val = `${_string_builder$8.val}${_p$25}`;
      const _p$26 = _string_builder$8.val;
      buf.val = `${buf.val}${_p$26}`;
      const _string_builder$9 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$27 = "<text x=\"";
      _string_builder$9.val = `${_string_builder$9.val}${_p$27}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$9, x + 90 | 0);
      const _p$28 = "\" y=\"118\" text-anchor=\"middle\" fill=\"#cbd5e1\" font-family=\"ui-monospace,monospace\" font-size=\"10\">";
      _string_builder$9.val = `${_string_builder$9.val}${_p$28}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$9, _M0FP215Sam_2dHui_2ddot9moon_2dzk11svg__escape(_sub));
      const _p$29 = "</text>";
      _string_builder$9.val = `${_string_builder$9.val}${_p$29}`;
      const _p$30 = _string_builder$9.val;
      buf.val = `${buf.val}${_p$30}`;
      _tmp$4 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _p$18 = "<rect x=\"24\" y=\"158\" width=\"772\" height=\"50\" rx=\"8\" fill=\"#1e293b\"/>";
  buf.val = `${buf.val}${_p$18}`;
  const _string_builder$7 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$19 = "<text x=\"40\" y=\"180\" fill=\"#e2e8f0\" font-family=\"ui-monospace,monospace\" font-size=\"12\">Shared Final Exponentiation: prod_i e(P_i, Q_i) ";
  _string_builder$7.val = `${_string_builder$7.val}${_p$19}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$7, eq_sym);
  const _p$20 = "</text>";
  _string_builder$7.val = `${_string_builder$7.val}${_p$20}`;
  const _p$21 = _string_builder$7.val;
  buf.val = `${buf.val}${_p$21}`;
  const _string_builder$8 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$22 = "<text x=\"40\" y=\"198\" fill=\"#94a3b8\" font-family=\"ui-monospace,monospace\" font-size=\"11\">R1CS: ";
  _string_builder$8.val = `${_string_builder$8.val}${_p$22}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$8, num_constraints);
  const _p$23 = " constraints, ";
  _string_builder$8.val = `${_string_builder$8.val}${_p$23}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder$8, num_wires);
  const _p$24 = " wires | pi_b.x0=";
  _string_builder$8.val = `${_string_builder$8.val}${_p$24}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$8, _M0FP215Sam_2dHui_2ddot9moon_2dzk11svg__escape(pb_short));
  const _p$25 = "</text>";
  _string_builder$8.val = `${_string_builder$8.val}${_p$25}`;
  const _p$26 = _string_builder$8.val;
  buf.val = `${buf.val}${_p$26}`;
  const _p$27 = "</svg>";
  buf.val = `${buf.val}${_p$27}`;
  return buf.val;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(l0, l1, l2, l3) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(l0, l1, l2, l3);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__u64(v) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(v, 0n, 0n, 0n);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563cmp(self, other) {
  if (BigInt.asUintN(64, self.l3) !== BigInt.asUintN(64, other.l3)) {
    return BigInt.asUintN(64, self.l3) < BigInt.asUintN(64, other.l3) ? -1 : 1;
  }
  if (BigInt.asUintN(64, self.l2) !== BigInt.asUintN(64, other.l2)) {
    return BigInt.asUintN(64, self.l2) < BigInt.asUintN(64, other.l2) ? -1 : 1;
  }
  if (BigInt.asUintN(64, self.l1) !== BigInt.asUintN(64, other.l1)) {
    return BigInt.asUintN(64, self.l1) < BigInt.asUintN(64, other.l1) ? -1 : 1;
  }
  if (BigInt.asUintN(64, self.l0) !== BigInt.asUintN(64, other.l0)) {
    return BigInt.asUintN(64, self.l0) < BigInt.asUintN(64, other.l0) ? -1 : 1;
  }
  return 0;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563bit(self, i) {
  if (i < 0 || i >= 256) {
    return false;
  }
  const limb = i < 64 ? self.l0 : i < 128 ? self.l1 : i < 192 ? self.l2 : self.l3;
  return BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, limb) >> BigInt(i & 63 & 63)) & 1n)) === BigInt.asUintN(64, 1n);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611bit__length(self) {
  let _tmp$2 = 255;
  while (true) {
    const i = _tmp$2;
    if (i >= 0) {
      if (_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563bit(self, i)) {
        return i + 1 | 0;
      }
      _tmp$2 = i - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return 0;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25615mul__small__add(self, factor, addend) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(addend, self.l0, factor, 0n);
  const _l0 = _bind._0;
  const _c0 = _bind._1;
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(0n, self.l1, factor, _c0);
  const _l1 = _bind$2._0;
  const _c1 = _bind$2._1;
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(0n, self.l2, factor, _c1);
  const _l2 = _bind$3._0;
  const _c2 = _bind$3._1;
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk3mac(0n, self.l3, factor, _c2);
  const _l3 = _bind$4._0;
  const _c3 = _bind$4._1;
  return { _0: new _M0TP215Sam_2dHui_2ddot9moon_2dzk4U256(_l0, _l1, _l2, _l3), _1: _c3 };
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25613from__decimal(s) {
  const trimmed = _M0MPC16string6String4trim(s, undefined);
  if ((trimmed.end - trimmed.start | 0) === 0) {
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error59Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidFieldElement("empty decimal string"));
  }
  let acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2564zeroN6recordS2573;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < (trimmed.end - trimmed.start | 0)) {
      if (i < 0 || i >= (trimmed.end - trimmed.start | 0)) {
        $panic();
      }
      const code = trimmed.str.charCodeAt(trimmed.start + i | 0);
      if (code < 48 || code > 57) {
        const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        const _p$2 = "non-digit in decimal string: ";
        _string_builder.val = `${_string_builder.val}${_p$2}`;
        _M0MPB13StringBuilder13write__objectGsE(_string_builder, s);
        return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error59Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidFieldElement(_string_builder.val));
      }
      const _p$2 = code - 48 | 0;
      const digit = BigInt.asUintN(64, BigInt(_p$2));
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25615mul__small__add(acc, 10n, digit);
      const _next = _bind._0;
      const _overflow = _bind._1;
      if (BigInt.asUintN(64, _overflow) !== BigInt.asUintN(64, 0n)) {
        const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        const _p$3 = "decimal overflows 256 bits: ";
        _string_builder.val = `${_string_builder.val}${_p$3}`;
        _M0MPB13StringBuilder13write__objectGsE(_string_builder, s);
        return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error59Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidFieldElement(_string_builder.val));
      }
      acc = _next;
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(acc);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__hex(s) {
  const trimmed = _M0MPC16string6String4trim(s, undefined);
  const body = _M0MPC16string10StringView11has__prefix(trimmed, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__hexN6recordS2727) || _M0MPC16string10StringView11has__prefix(trimmed, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__hexN6recordS2728) ? _M0MPC16string10StringView9to__owned(_M0MPC16string10StringView21clamped__view_2einner(trimmed, 2, undefined)) : _M0MPC16string10StringView9to__owned(trimmed);
  if (body.length === 0) {
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error59Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidFieldElement("empty hex string"));
  }
  let acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2564zeroN6recordS2573;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < body.length) {
      const code = i >>> 0 < body.length ? body.charCodeAt(i) : $oob();
      let nib;
      if (code >= 48 && code <= 57) {
        const _p$2 = code - 48 | 0;
        nib = BigInt.asUintN(64, BigInt(_p$2));
      } else {
        if (code >= 97 && code <= 102) {
          const _p$2 = code - 87 | 0;
          nib = BigInt.asUintN(64, BigInt(_p$2));
        } else {
          if (code >= 65 && code <= 70) {
            const _p$2 = code - 55 | 0;
            nib = BigInt.asUintN(64, BigInt(_p$2));
          } else {
            const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
            const _p$2 = "invalid hex character in: ";
            _string_builder.val = `${_string_builder.val}${_p$2}`;
            _M0MPB13StringBuilder13write__objectGsE(_string_builder, s);
            return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error59Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidFieldElement(_string_builder.val));
          }
        }
      }
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25615mul__small__add(acc, 16n, nib);
      const _next = _bind._0;
      const _overflow = _bind._1;
      if (BigInt.asUintN(64, _overflow) !== BigInt.asUintN(64, 0n)) {
        const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        const _p$2 = "hex overflows 256 bits: ";
        _string_builder.val = `${_string_builder.val}${_p$2}`;
        _M0MPB13StringBuilder13write__objectGsE(_string_builder, s);
        return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error59Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidFieldElement(_string_builder.val));
      }
      acc = _next;
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk4U256RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(acc);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__str(s) {
  const trimmed = _M0MPC16string6String4trim(s, undefined);
  return _M0MPC16string10StringView11has__prefix(trimmed, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__strN6recordS2742) || _M0MPC16string10StringView11has__prefix(trimmed, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__strN6recordS2743) ? _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__hex(_M0MPC16string10StringView9to__owned(trimmed)) : _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25613from__decimal(_M0MPC16string10StringView9to__owned(trimmed));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr(s) {
  return new _M0DTPC14json4Json6String(s);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(items) {
  return new _M0DTPC14json4Json5Array(items);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk22fq2__to__snarkjs__json(v) {
  return _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp11to__decimal(v.c0)), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp11to__decimal(v.c1))], 2));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk22fq6__to__snarkjs__json(v) {
  return _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk22fq2__to__snarkjs__json(v.c0), _M0FP215Sam_2dHui_2ddot9moon_2dzk22fq2__to__snarkjs__json(v.c1), _M0FP215Sam_2dHui_2ddot9moon_2dzk22fq2__to__snarkjs__json(v.c2)], 3));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk23fq12__to__snarkjs__json(v) {
  return _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk22fq6__to__snarkjs__json(v.c0), _M0FP215Sam_2dHui_2ddot9moon_2dzk22fq6__to__snarkjs__json(v.c1)], 2));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk21g1__to__snarkjs__json(p) {
  return p.infinity ? _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("0"), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("1"), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("0")], 3)) : _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp11to__decimal(p.x)), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp11to__decimal(p.y)), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("1")], 3));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk21g2__to__snarkjs__json(q) {
  return q.infinity ? _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("0"), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("0")], 2)), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("1"), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("0")], 2)), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("0"), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("0")], 2))], 3)) : _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk22fq2__to__snarkjs__json(q.x), _M0FP215Sam_2dHui_2ddot9moon_2dzk22fq2__to__snarkjs__json(q.y), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(new _M0TPB5ArrayGRPC14json4JsonE([_M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("1"), _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("0")], 2))], 3));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(self, other) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25610add__carry(self.v, other.v);
  const _sum = _bind._0;
  const _bind$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611sub__borrow(_sum, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp__modulus);
  const _borrow = _bind$2._0;
  const _sub = _bind$2._1;
  return BigInt.asUintN(64, _borrow) === BigInt.asUintN(64, 0n) ? new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(_sub) : new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(_sum);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self, other) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(self.c0, other.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(self.c1, other.c1));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(self, self);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(self, other) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611sub__borrow(self.v, other.v);
  const _borrow = _bind._0;
  const _diff = _bind._1;
  if (BigInt.asUintN(64, _borrow) === BigInt.asUintN(64, 0n)) {
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(_diff);
  } else {
    const _bind$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25610add__carry(_diff, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp__modulus);
    const _wrapped = _bind$2._0;
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(_wrapped);
  }
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(self) {
  const c0_2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(self.c0);
  const c0_4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(c0_2);
  const c0_8 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(c0_4);
  const c0_9 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(c0_8, self.c0);
  const c1_2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(self.c1);
  const c1_4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(c1_2);
  const c1_8 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(c1_4);
  const c1_9 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(c1_8, self.c1);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(c0_9, self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(self.c0, c1_9));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self, other) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(_M0FP215Sam_2dHui_2ddot9moon_2dzk9mont__mul(self.v, other.v, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp__modulus, _M0FP215Sam_2dHui_2ddot9moon_2dzk7fp__inv));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self) {
  const ab = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.c0, self.c1);
  const c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(self.c0, self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(self.c0, self.c1));
  const c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(ab);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(c0, c1);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(self, other) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(self.c0, other.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(self.c1, other.c1));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp4__square(a, b) {
  const t0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(a);
  const t1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(b);
  const r0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(t1), t0);
  const r1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(a, b)), t0), t1);
  return { _0: r0, _1: r1 };
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(self) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(self.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(self.c1));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63new(c0, c1, c2) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(c0, c1, c2);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1218cyclotomic__square(self) {
  const z0 = self.c0.c0;
  const z4 = self.c0.c1;
  const z3 = self.c0.c2;
  const z2 = self.c1.c0;
  const z1 = self.c1.c1;
  const z5 = self.c1.c2;
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp4__square(z0, z1);
  const _t0 = _bind._0;
  const _t1 = _bind._1;
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp4__square(z2, z3);
  const _t2 = _bind$2._0;
  const _t3 = _bind$2._1;
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp4__square(z4, z5);
  const _t4 = _bind$3._0;
  const _t5 = _bind$3._1;
  const out_c0_c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_t0, z0)), _t0);
  const out_c0_c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_t2, z4)), _t2);
  const out_c0_c2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_t4, z3)), _t4);
  const t5_xi = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(_t5);
  const out_c1_c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(t5_xi, z2)), t5_xi);
  const out_c1_c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_t1, z1)), _t1);
  const out_c1_c2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_t3, z5)), _t3);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63new(out_c0_c0, out_c0_c1, out_c0_c2), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63new(out_c1_c0, out_c1_c1, out_c1_c2));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63add(self, other) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.c0, other.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.c1, other.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.c2, other.c2));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self, other) {
  const aa = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.c0, other.c0);
  const bb = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.c1, other.c1);
  const c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(aa, bb);
  const c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(self.c0, self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(other.c0, other.c1)), aa), bb);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(c0, c1);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63mul(self, other) {
  const v0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c0, other.c0);
  const v1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c1, other.c1);
  const v2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c2, other.c2);
  const c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.c1, self.c2), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(other.c1, other.c2)), v1), v2)), v0);
  const c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.c0, self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(other.c0, other.c1)), v0), v1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(v2));
  const c2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.c0, self.c2), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(other.c0, other.c2)), v0), v2), v1);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(c0, c1, c2);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq619mul__by__nonresidue(self) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(self.c2), self.c0, self.c1);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63sub(self, other) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(self.c0, other.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(self.c1, other.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(self.c2, other.c2));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(self, other) {
  const aa = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63mul(self.c0, other.c0);
  const bb = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63mul(self.c1, other.c1);
  const c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq619mul__by__nonresidue(bb), aa);
  const c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63add(self.c0, self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63add(other.c0, other.c1)), aa), bb);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(c0, c1);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk9cyc__pow6(a) {
  const a2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1218cyclotomic__square(a);
  const a4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1218cyclotomic__square(a2);
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(a4, a2);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8is__zero(self) {
  const _p$2 = self.v;
  return BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, _p$2.l0 | _p$2.l1) | _p$2.l2) | _p$2.l3)) === BigInt.asUintN(64, 0n);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3neg(self) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8is__zero(self)) {
    return self;
  } else {
    const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611sub__borrow(_M0FP215Sam_2dHui_2ddot9moon_2dzk11fp__modulus, self.v);
    const _diff = _bind._1;
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(_diff);
  }
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23neg(self) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3neg(self.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3neg(self.c1));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63neg(self) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23neg(self.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23neg(self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23neg(self.c2));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq129conjugate(self) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(self.c0, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63neg(self.c1));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp4zero() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2564zeroN6recordS2573);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23one() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3oneN6recordS2855, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp4zero());
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq24zero() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp4zero(), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp4zero());
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63one() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23one(), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq24zero(), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq24zero());
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq64zero() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq24zero(), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq24zero(), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq24zero());
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123one() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63one(), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq64zero());
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1220cyclotomic__pow__u64(self, exp) {
  let res = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123one();
  let started = false;
  let _tmp$2 = 63;
  while (true) {
    const i = _tmp$2;
    if (i >= 0) {
      if (started) {
        res = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1218cyclotomic__square(res);
      }
      if (BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, exp) >> BigInt(i & 63)) & 1n)) === BigInt.asUintN(64, 1n)) {
        res = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(res, self);
        started = true;
      }
      _tmp$2 = i - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return res;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__raw(v) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(v);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(self, s) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.c0, s), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.c1, s));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq29conjugate(self) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(self.c0, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3neg(self.c1));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq614frobenius__map(self, power) {
  const p = ((power % 6 | 0) + 6 | 0) % 6 | 0;
  switch (p) {
    case 0: {
      return self;
    }
    case 1: {
      return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq29conjugate(self.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq29conjugate(self.c1), _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob1__c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq29conjugate(self.c2), _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob1__c2));
    }
    case 2: {
      return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(self.c0, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(self.c1, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob2__c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(self.c2, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob2__c2));
    }
    case 3: {
      return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq29conjugate(self.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq29conjugate(self.c1), _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob3__c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq29conjugate(self.c2), _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq6__frob3__c2));
    }
    default: {
      let acc = self;
      let _tmp$2 = 0;
      while (true) {
        const _i = _tmp$2;
        if (_i < p) {
          acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq614frobenius__map(acc, 1);
          _tmp$2 = _i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return acc;
    }
  }
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1214frobenius__map(self, power) {
  const p = ((power % 12 | 0) + 12 | 0) % 12 | 0;
  switch (p) {
    case 0: {
      return self;
    }
    case 1: {
      const c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq614frobenius__map(self.c0, 1);
      const c1_raw = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq614frobenius__map(self.c1, 1);
      const c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63new(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(c1_raw.c0, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob1__w), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(c1_raw.c1, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob1__w), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(c1_raw.c2, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob1__w));
      return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(c0, c1);
    }
    case 2: {
      const c0$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq614frobenius__map(self.c0, 2);
      const c1_raw$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq614frobenius__map(self.c1, 2);
      const c1$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63new(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(c1_raw$2.c0, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob2__w), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(c1_raw$2.c1, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob2__w), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(c1_raw$2.c2, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob2__w));
      return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(c0$2, c1$2);
    }
    case 3: {
      const c0$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq614frobenius__map(self.c0, 3);
      const c1_raw$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq614frobenius__map(self.c1, 3);
      const c1$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63new(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(c1_raw$3.c0, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob3__w), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(c1_raw$3.c1, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob3__w), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(c1_raw$3.c2, _M0FP215Sam_2dHui_2ddot9moon_2dzk14fq12__frob3__w));
      return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(c0$3, c1$3);
    }
    case 6: {
      return _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq129conjugate(self);
    }
    default: {
      let acc = self;
      let _tmp$2 = 0;
      while (true) {
        const _i = _tmp$2;
        if (_i < p) {
          acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1214frobenius__map(acc, 1);
          _tmp$2 = _i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return acc;
    }
  }
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self, self);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3pow(self, exp) {
  let res = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3oneN6recordS2855;
  let base = self;
  const bits = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611bit__length(exp);
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < bits) {
      if (_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563bit(exp, i)) {
        res = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(res, base);
      }
      base = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(base);
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return res;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3inv(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8is__zero(self) ? undefined : _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3pow(self, _M0FP215Sam_2dHui_2ddot9moon_2dzk12fp__minus__2);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23inv(self) {
  const norm = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(self.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(self.c1));
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3inv(norm);
  if (_bind === undefined) {
    return undefined;
  } else {
    const _Some = _bind;
    const _t = _Some;
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.c0, _t), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3neg(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.c1, _t)));
  }
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63inv(self) {
  const c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c1, self.c2)));
  const c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.c2)), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c0, self.c1));
  const c2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c0, self.c2));
  const norm = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c2, c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c1, c2))), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c0, c0));
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23inv(norm);
  if (_bind === undefined) {
    return undefined;
  } else {
    const _Some = _bind;
    const _t = _Some;
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(c0, _t), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(c1, _t), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(c2, _t));
  }
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq66square(self) {
  const s0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.c0);
  const ab = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c0, self.c1);
  const s1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(ab);
  const s2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(self.c0, self.c1), self.c2));
  const bc = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c1, self.c2);
  const s3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(bc);
  const s4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.c2);
  const c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(s3), s0);
  const c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(s4), s1);
  const c2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(s1, s2), s3), s0), s4);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(c0, c1, c2);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123inv(self) {
  const norm = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq66square(self.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq619mul__by__nonresidue(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq66square(self.c1)));
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63inv(norm);
  if (_bind === undefined) {
    return undefined;
  } else {
    const _Some = _bind;
    const _t = _Some;
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63mul(self.c0, _t), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63neg(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63mul(self.c1, _t)));
  }
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk21final__exponentiation(f) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123inv(f);
  let f_inv;
  if (_bind === undefined) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123one();
  } else {
    const _Some = _bind;
    f_inv = _Some;
  }
  const f1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq129conjugate(f), f_inv);
  const f2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1214frobenius__map(f1, 2), f1);
  const fx = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1220cyclotomic__pow__u64(f2, _M0FP215Sam_2dHui_2ddot9moon_2dzk5bn__x);
  const fx2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1220cyclotomic__pow__u64(fx, _M0FP215Sam_2dHui_2ddot9moon_2dzk5bn__x);
  const fx3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1220cyclotomic__pow__u64(fx2, _M0FP215Sam_2dHui_2ddot9moon_2dzk5bn__x);
  const f6x = _M0FP215Sam_2dHui_2ddot9moon_2dzk9cyc__pow6(fx);
  const f6x2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk9cyc__pow6(fx2);
  const f6x3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk9cyc__pow6(fx3);
  const f12x = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1218cyclotomic__square(f6x);
  const f18x = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(f12x, f6x);
  const f12x2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1218cyclotomic__square(f6x2);
  const f18x2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(f12x2, f6x2);
  const f30x2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(f18x2, f12x2);
  const f36x3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk9cyc__pow6(f6x3);
  const y0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq129conjugate(_M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(f36x3, f30x2), f18x), _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1218cyclotomic__square(f2)));
  const y1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq129conjugate(_M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(f36x3, f18x2), f12x)), f2);
  const y2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(f6x2, f2);
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123mul(y0, _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1214frobenius__map(y1, 1)), _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1214frobenius__map(y2, 2)), _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1214frobenius__map(f2, 3));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk17miller__add__step(t, q, p) {
  const theta = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(t.y, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(q.y, t.z));
  const lambda = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(t.x, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(q.x, t.z));
  const c = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(theta);
  const d = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(lambda);
  const e = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(lambda, d);
  const f = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(t.z, c);
  const g = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(t.x, d);
  const h = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(e, f), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(g));
  const new_x = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(lambda, h);
  const new_y = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(theta, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(g, h)), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(e, t.y));
  const new_z = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(t.z, e);
  t.x = new_x;
  t.y = new_y;
  t.z = new_z;
  const c4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(theta, q.x), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(lambda, q.y));
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk9LineCoeff(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(lambda, p.y), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23neg(theta), p.x), c4);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__u64(x) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(_M0FP215Sam_2dHui_2ddot9moon_2dzk9mont__mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__u64(x), _M0FP215Sam_2dHui_2ddot9moon_2dzk6fp__r2, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp__modulus, _M0FP215Sam_2dHui_2ddot9moon_2dzk7fp__inv));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk20miller__double__step(t, p) {
  const a = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(t.x, t.y), _M0FP215Sam_2dHui_2ddot9moon_2dzk10fp__inv__2);
  const b = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(t.y);
  const c = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(t.z);
  const d = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(c), c);
  const e = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0FP215Sam_2dHui_2ddot9moon_2dzk5g2__b, d);
  const f = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(e), e);
  const g = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(b, f), _M0FP215Sam_2dHui_2ddot9moon_2dzk10fp__inv__2);
  const h = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(t.y, t.z)), b), c);
  const i = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(e, b);
  const j = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(t.x);
  const e2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(e);
  const new_x = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(a, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(b, f));
  const new_y = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(g), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(e2), e2));
  const new_z = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(b, h);
  t.x = new_x;
  t.y = new_y;
  t.z = new_z;
  const j3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(j), j);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk9LineCoeff(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23neg(h), p.y), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(j3, p.x), i);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq611mul__by__01(self, b0, b1) {
  const a_a = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c0, b0);
  const b_b = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c1, b1);
  const t1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq219mul__by__nonresidue(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.c1, self.c2), b1), b_b)), a_a);
  const t2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.c0, self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(b0, b1)), a_a), b_b);
  const t3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c2, b0), b_b);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(t1, t2, t3);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1212mul__by__034(self, c0, c3, c4) {
  const a = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63new(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c0.c0, c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c0.c1, c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.c0.c2, c0));
  const b = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq611mul__by__01(self.c1, c3, c4);
  const e = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq611mul__by__01(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63add(self.c0, self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(c0, c3), c4);
  const new_c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63sub(e, a), b);
  const new_c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq619mul__by__nonresidue(b), a);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(new_c0, new_c1);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq66double(self) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq6(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(self.c0), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(self.c2));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq126square(self) {
  const ab = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63mul(self.c0, self.c1);
  const c0 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63add(self.c0, self.c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq63add(self.c0, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq619mul__by__nonresidue(self.c1))), ab), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq619mul__by__nonresidue(ab));
  const c1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq66double(ab);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk4Fq12(c0, c1);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine17frobenius__map__1(self) {
  return self.infinity ? self : new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G2Affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq29conjugate(self.x), _M0FP215Sam_2dHui_2ddot9moon_2dzk12g2__frob1__x), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq29conjugate(self.y), _M0FP215Sam_2dHui_2ddot9moon_2dzk12g2__frob1__y), false);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine17frobenius__map__2(self) {
  return self.infinity ? self : new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G2Affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(self.x, _M0FP215Sam_2dHui_2ddot9moon_2dzk12g2__frob2__x), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq27mul__fp(self.y, _M0FP215Sam_2dHui_2ddot9moon_2dzk12g2__frob2__y), false);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine3neg(self) {
  return self.infinity ? self : new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G2Affine(self.x, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23neg(self.y), false);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk12miller__loop(pairs) {
  const active_p = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE([], 0);
  const active_q = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineE([], 0);
  const active_neg_q = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineE([], 0);
  const active_t = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk7G2HomogE([], 0);
  const _bind = pairs.len;
  const _bind$2 = pairs.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind) {
      const pair = _bind$2[_];
      const _p$2 = pair._0;
      const _q = pair._1;
      if (!_p$2.infinity && !_q.infinity) {
        _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(active_p, _p$2);
        _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(active_q, _q);
        _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(active_neg_q, _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine3neg(_q));
        _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(active_t, new _M0TP215Sam_2dHui_2ddot9moon_2dzk7G2Homog(_q.x, _q.y, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23one()));
      }
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const m = active_p.len;
  if (m === 0) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123one();
  }
  let f = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123one();
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14ate__loop__naf.length;
  let _tmp$3 = 0;
  while (true) {
    const _ = _tmp$3;
    if (_ < _bind$3) {
      const bit = _M0FP215Sam_2dHui_2ddot9moon_2dzk14ate__loop__naf[_];
      f = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq126square(f);
      let _tmp$4 = 0;
      while (true) {
        const i = _tmp$4;
        if (i < m) {
          if (i < 0 || i >= active_t.len) {
            $panic();
          }
          const _tmp$5 = active_t.buf[i];
          if (i < 0 || i >= active_p.len) {
            $panic();
          }
          const l = _M0FP215Sam_2dHui_2ddot9moon_2dzk20miller__double__step(_tmp$5, active_p.buf[i]);
          f = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1212mul__by__034(f, l.c0, l.c3, l.c4);
          if (bit === 1) {
            if (i < 0 || i >= active_t.len) {
              $panic();
            }
            const _tmp$6 = active_t.buf[i];
            if (i < 0 || i >= active_q.len) {
              $panic();
            }
            const _tmp$7 = active_q.buf[i];
            if (i < 0 || i >= active_p.len) {
              $panic();
            }
            const la = _M0FP215Sam_2dHui_2ddot9moon_2dzk17miller__add__step(_tmp$6, _tmp$7, active_p.buf[i]);
            f = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1212mul__by__034(f, la.c0, la.c3, la.c4);
          } else {
            if (bit === -1) {
              if (i < 0 || i >= active_t.len) {
                $panic();
              }
              const _tmp$6 = active_t.buf[i];
              if (i < 0 || i >= active_neg_q.len) {
                $panic();
              }
              const _tmp$7 = active_neg_q.buf[i];
              if (i < 0 || i >= active_p.len) {
                $panic();
              }
              const la = _M0FP215Sam_2dHui_2ddot9moon_2dzk17miller__add__step(_tmp$6, _tmp$7, active_p.buf[i]);
              f = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1212mul__by__034(f, la.c0, la.c3, la.c4);
            }
          }
          _tmp$4 = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$3 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let _tmp$4 = 0;
  while (true) {
    const i = _tmp$4;
    if (i < m) {
      if (i < 0 || i >= active_q.len) {
        $panic();
      }
      const q1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine17frobenius__map__1(active_q.buf[i]);
      if (i < 0 || i >= active_t.len) {
        $panic();
      }
      const _tmp$5 = active_t.buf[i];
      if (i < 0 || i >= active_p.len) {
        $panic();
      }
      const l1 = _M0FP215Sam_2dHui_2ddot9moon_2dzk17miller__add__step(_tmp$5, q1, active_p.buf[i]);
      f = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1212mul__by__034(f, l1.c0, l1.c3, l1.c4);
      if (i < 0 || i >= active_q.len) {
        $panic();
      }
      const neg_q2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine3neg(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine17frobenius__map__2(active_q.buf[i]));
      if (i < 0 || i >= active_t.len) {
        $panic();
      }
      const _tmp$6 = active_t.buf[i];
      if (i < 0 || i >= active_p.len) {
        $panic();
      }
      const l2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk17miller__add__step(_tmp$6, neg_q2, active_p.buf[i]);
      f = _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq1212mul__by__034(f, l2.c0, l2.c3, l2.c4);
      _tmp$4 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return f;
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk7pairing(p, q) {
  if (p.infinity || q.infinity) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123one();
  }
  return _M0FP215Sam_2dHui_2ddot9moon_2dzk21final__exponentiation(_M0FP215Sam_2dHui_2ddot9moon_2dzk12miller__loop(new _M0TPB5ArrayGURP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineEE([{ _0: p, _1: q }], 1)));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk21vk__to__snarkjs__json(vk) {
  const ic_arr = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  const _bind = vk.ic;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$2) {
      const pt = _bind$3[_];
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(ic_arr, _M0FP215Sam_2dHui_2ddot9moon_2dzk21g1__to__snarkjs__json(pt));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const alphabeta = _M0FP215Sam_2dHui_2ddot9moon_2dzk7pairing(vk.alpha_g1, vk.beta_g2);
  const _tmp$3 = { _0: "protocol", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("groth16") };
  const _tmp$4 = { _0: "curve", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("bn128") };
  const _p$2 = (vk.ic.len - 1 | 0) + 0;
  const _p$3 = undefined;
  const _bind$4 = [_tmp$3, _tmp$4, { _0: "nPublic", _1: new _M0DTPC14json4Json6Number(_p$2, _p$3) }, { _0: "vk_alpha_1", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk21g1__to__snarkjs__json(vk.alpha_g1) }, { _0: "vk_beta_2", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk21g2__to__snarkjs__json(vk.beta_g2) }, { _0: "vk_gamma_2", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk21g2__to__snarkjs__json(vk.gamma_g2) }, { _0: "vk_delta_2", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk21g2__to__snarkjs__json(vk.delta_g2) }, { _0: "vk_alphabeta_12", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk23fq12__to__snarkjs__json(alphabeta) }, { _0: "IC", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(ic_arr) }];
  const obj = _M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind$4, 0, 9), undefined);
  return new _M0DTPC14json4Json6Object(obj);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk24proof__to__snarkjs__json(proof) {
  const _bind = [{ _0: "pi_a", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk21g1__to__snarkjs__json(proof.a) }, { _0: "pi_b", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk21g2__to__snarkjs__json(proof.b) }, { _0: "pi_c", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk21g1__to__snarkjs__json(proof.c) }, { _0: "protocol", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("groth16") }, { _0: "curve", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr("bn128") }];
  const obj = _M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind, 0, 5), undefined);
  return new _M0DTPC14json4Json6Object(obj);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk33public__inputs__to__snarkjs__json(inputs) {
  const arr = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  const _bind = inputs.len;
  const _bind$2 = inputs.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind) {
      const x = _bind$2[_];
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(arr, _M0FP215Sam_2dHui_2ddot9moon_2dzk4jstr(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr11to__decimal(x)));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0FP215Sam_2dHui_2ddot9moon_2dzk4jarr(arr);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk14expect__string(j, ctx) {
  if (j.$tag === 4) {
    const _String = j;
    const _s = _String._0;
    return new _M0DTPC16result6ResultGsRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_s);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "expected string for ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, ctx);
    return new _M0DTPC16result6ResultGsRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson(_string_builder.val));
  }
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk13expect__array(j, ctx) {
  if (j.$tag === 5) {
    const _Array = j;
    const _a = _Array._0;
    return new _M0DTPC16result6ResultGRPB5ArrayGRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_a);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "expected array for ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, ctx);
    return new _M0DTPC16result6ResultGRPB5ArrayGRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson(_string_builder.val));
  }
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk14expect__object(j, ctx) {
  if (j.$tag === 6) {
    const _Object = j;
    const _m = _Object._0;
    return new _M0DTPC16result6ResultGRPB3MapGsRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_m);
  } else {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "expected object for ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, ctx);
    return new _M0DTPC16result6ResultGRPB3MapGsRPC14json4JsonERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson(_string_builder.val));
  }
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk10get__field(m, key, ctx) {
  const _bind = _M0MPB3Map3getGsRPC14json4JsonE(m, key);
  if (_bind === undefined) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "missing field '";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, key);
    const _p$3 = "' in ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, ctx);
    return new _M0DTPC16result6ResultGRPC14json4JsonRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson(_string_builder.val));
  } else {
    const _Some = _bind;
    const _v = _Some;
    return new _M0DTPC16result6ResultGRPC14json4JsonRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_v);
  }
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp10from__u256(u) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563cmp(u, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp__modulus) >= 0) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "Fp element >= p: ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611to__decimal(u));
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FpRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error59Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidFieldElement(_string_builder.val));
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FpRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fp(_M0FP215Sam_2dHui_2ddot9moon_2dzk9mont__mul(u, _M0FP215Sam_2dHui_2ddot9moon_2dzk6fp__r2, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fp__modulus, _M0FP215Sam_2dHui_2ddot9moon_2dzk7fp__inv)));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__str(s) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__str(s);
  let _tmp$2;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    _tmp$2 = _ok._0;
  } else {
    return _bind;
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp10from__u256(_tmp$2);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23new(c0, c1) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk3Fq2(c0, c1);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk16parse__fq2__json(j, ctx) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk13expect__array(j, ctx);
  let a;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    a = _ok._0;
  } else {
    return _bind;
  }
  if (a.len !== 2) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "expected 2 elements for Fq2 in ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, ctx);
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk3Fq2RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson(_string_builder.val));
  }
  if (0 >= a.len) {
    $panic();
  }
  const _tmp$2 = a.buf[0];
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, ctx);
  const _p$2 = "[0]";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14expect__string(_tmp$2, _string_builder.val);
  let _tmp$3;
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    _tmp$3 = _ok._0;
  } else {
    return _bind$2;
  }
  const _bind$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__str(_tmp$3);
  let c0;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    c0 = _ok._0;
  } else {
    return _bind$3;
  }
  if (1 >= a.len) {
    $panic();
  }
  const _tmp$4 = a.buf[1];
  const _string_builder$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$2, ctx);
  const _p$3 = "[1]";
  _string_builder$2.val = `${_string_builder$2.val}${_p$3}`;
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14expect__string(_tmp$4, _string_builder$2.val);
  let _tmp$5;
  if (_bind$4.$tag === 1) {
    const _ok = _bind$4;
    _tmp$5 = _ok._0;
  } else {
    return _bind$4;
  }
  const _bind$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__str(_tmp$5);
  let c1;
  if (_bind$5.$tag === 1) {
    const _ok = _bind$5;
    c1 = _ok._0;
  } else {
    return _bind$5;
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk3Fq2RP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23new(c0, c1));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine13is__on__curve(self) {
  if (self.infinity) {
    return true;
  }
  return _M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB2Eq5equal(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(self.y), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(self.x), self.x), _M0FP215Sam_2dHui_2ddot9moon_2dzk5g1__b));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine8from__xy(x, y) {
  const pt = new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G1Affine(x, y, false);
  if (!_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine13is__on__curve(pt)) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "G1 point not on curve y^2 = x^3 + 3: (";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGRP215Sam_2dHui_2ddot9moon_2dzk2FpE(_string_builder, x);
    const _p$3 = ", ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGRP215Sam_2dHui_2ddot9moon_2dzk2FpE(_string_builder, y);
    const _p$4 = ")";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error57Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidCurvePoint(_string_builder.val));
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(pt);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine8identity() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G1Affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp4zero(), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp4zero(), true);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine18from__xy__or__zero(x, y) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8is__zero(x) && _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8is__zero(y)) {
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine8identity());
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine8from__xy(x, y);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk31g1__from__snarkjs__json_2einner(j, ctx) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk13expect__array(j, ctx);
  let a;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    a = _ok._0;
  } else {
    return _bind;
  }
  if (a.len !== 2 && a.len !== 3) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "expected 2 or 3 coordinates for ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, ctx);
    const _p$3 = ", got ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, a.len);
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson(_string_builder.val));
  }
  if (0 >= a.len) {
    $panic();
  }
  const _tmp$2 = a.buf[0];
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, ctx);
  const _p$2 = "[0]";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14expect__string(_tmp$2, _string_builder.val);
  let _tmp$3;
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    _tmp$3 = _ok._0;
  } else {
    return _bind$2;
  }
  const _bind$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__str(_tmp$3);
  let x;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    x = _ok._0;
  } else {
    return _bind$3;
  }
  if (1 >= a.len) {
    $panic();
  }
  const _tmp$4 = a.buf[1];
  const _string_builder$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$2, ctx);
  const _p$3 = "[1]";
  _string_builder$2.val = `${_string_builder$2.val}${_p$3}`;
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14expect__string(_tmp$4, _string_builder$2.val);
  let _tmp$5;
  if (_bind$4.$tag === 1) {
    const _ok = _bind$4;
    _tmp$5 = _ok._0;
  } else {
    return _bind$4;
  }
  const _bind$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__str(_tmp$5);
  let y;
  if (_bind$5.$tag === 1) {
    const _ok = _bind$5;
    y = _ok._0;
  } else {
    return _bind$5;
  }
  if (a.len === 3) {
    if (2 >= a.len) {
      $panic();
    }
    const _tmp$6 = a.buf[2];
    const _string_builder$3 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0MPB13StringBuilder13write__objectGsE(_string_builder$3, ctx);
    const _p$4 = "[2]";
    _string_builder$3.val = `${_string_builder$3.val}${_p$4}`;
    const _bind$6 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14expect__string(_tmp$6, _string_builder$3.val);
    let _tmp$7;
    if (_bind$6.$tag === 1) {
      const _ok = _bind$6;
      _tmp$7 = _ok._0;
    } else {
      return _bind$6;
    }
    const _bind$7 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__str(_tmp$7);
    let z;
    if (_bind$7.$tag === 1) {
      const _ok = _bind$7;
      z = _ok._0;
    } else {
      return _bind$7;
    }
    if (_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8is__zero(z)) {
      return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine8identity());
    }
    if (_M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB2Eq5equal(z, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3oneN6recordS2855)) {
      const _bind$8 = _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine8from__xy(x, y);
      let _tmp$8;
      if (_bind$8.$tag === 1) {
        const _ok = _bind$8;
        _tmp$8 = _ok._0;
      } else {
        return _bind$8;
      }
      return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_tmp$8);
    }
    const _p$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3inv(z);
    let z_inv;
    if (_p$5 === undefined) {
      z_inv = $panic();
    } else {
      const _p$6 = _p$5;
      z_inv = _p$6;
    }
    const z_inv2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(z_inv);
    const z_inv3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(z_inv2, z_inv);
    const _bind$8 = _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine8from__xy(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(x, z_inv2), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(y, z_inv3));
    let _tmp$8;
    if (_bind$8.$tag === 1) {
      const _ok = _bind$8;
      _tmp$8 = _ok._0;
    } else {
      return _bind$8;
    }
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_tmp$8);
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine18from__xy__or__zero(x, y);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq28is__zero(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8is__zero(self.c0) && _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8is__zero(self.c1);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine13is__on__curve(self) {
  if (self.infinity) {
    return true;
  }
  return _M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq2PB2Eq5equal(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.y), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.x), self.x), _M0FP215Sam_2dHui_2ddot9moon_2dzk5g2__b));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G2Projective(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq24zero(), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23one(), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq24zero());
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine14to__projective(self) {
  return self.infinity ? _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity() : new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G2Projective(self.x, self.y, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23one());
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective12is__identity(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq28is__zero(self.z);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective6double(self) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective12is__identity(self) || _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq28is__zero(self.y)) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity();
  }
  const a = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.x);
  const b = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.y);
  const c = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(b);
  const d = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.x, b)), a), c));
  const e = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(a), a);
  const f = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(e);
  const x3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(f, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(d));
  const c8 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(c)));
  const y3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(e, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(d, x3)), c8);
  const z3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.y, self.z));
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G2Projective(x3, y3, z3);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective3add(self, other) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective12is__identity(self)) {
    return other;
  }
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective12is__identity(other)) {
    return self;
  }
  const z1z1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.z);
  const z2z2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(other.z);
  const u1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.x, z2z2);
  const u2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(other.x, z1z1);
  const s1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.y, other.z), z2z2);
  const s2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(other.y, self.z), z1z1);
  if (_M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq2PB2Eq5equal(u1, u2)) {
    if (_M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq2PB2Eq5equal(s1, s2)) {
      return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective6double(self);
    } else {
      return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity();
    }
  }
  const h = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(u2, u1);
  const i = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(h));
  const j = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(h, i);
  const r = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(s2, s1));
  const v = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(u1, i);
  const x3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(r), j), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(v));
  const y3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(r, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(v, x3)), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(s1, j)));
  const z3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.z, other.z)), z1z1), z2z2), h);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G2Projective(x3, y3, z3);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective17scalar__mul__u256(self, s) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective12is__identity(self) || BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, s.l0 | s.l1) | s.l2) | s.l3)) === BigInt.asUintN(64, 0n)) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity();
  }
  const table = $make_array_len_and_init(16, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity());
  if (1 >>> 0 < table.length) {
    table[1] = self;
  } else {
    $oob();
  }
  let _tmp$2 = 2;
  while (true) {
    const i = _tmp$2;
    if (i < 16) {
      const _tmp$3 = i - 1 | 0;
      if (i >>> 0 < table.length) {
        table[i] = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective3add(_tmp$3 >>> 0 < table.length ? table[_tmp$3] : $oob(), self);
      } else {
        $oob();
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity();
  const limbs = [s.l3, s.l2, s.l1, s.l0];
  let started = false;
  let _tmp$3 = 0;
  while (true) {
    const li = _tmp$3;
    if (li < 4) {
      const v = li >>> 0 < limbs.length ? limbs[li] : $oob();
      let _tmp$4 = 60;
      while (true) {
        const sh = _tmp$4;
        if (sh >= 0) {
          if (started) {
            acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective6double(acc))));
          }
          const w = Number(BigInt.asIntN(32, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, v) >> BigInt(sh & 63)) & 15n))) | 0;
          if (w !== 0) {
            acc = started ? _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective3add(acc, w >>> 0 < table.length ? table[w] : $oob()) : w >>> 0 < table.length ? table[w] : $oob();
            started = true;
          }
          _tmp$4 = sh - 4 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$3 = li + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return acc;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine16is__in__subgroup(self) {
  if (self.infinity) {
    return true;
  }
  if (!_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine13is__on__curve(self)) {
    return false;
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective12is__identity(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective17scalar__mul__u256(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine14to__projective(self), _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine8from__xy(x, y) {
  const pt = new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G2Affine(x, y, false);
  if (!_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine13is__on__curve(pt)) {
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error57Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidCurvePoint("G2 point not on twist curve"));
  }
  if (!_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine16is__in__subgroup(pt)) {
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error55Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidSubgroup("G2 point not in prime-order subgroup"));
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(pt);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine8identity() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G2Affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq24zero(), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq24zero(), true);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine18from__xy__or__zero(x, y) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq28is__zero(x) && _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq28is__zero(y)) {
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine8identity());
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine8from__xy(x, y);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk31g2__from__snarkjs__json_2einner(j, ctx) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk13expect__array(j, ctx);
  let a;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    a = _ok._0;
  } else {
    return _bind;
  }
  if (a.len !== 2 && a.len !== 3) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "expected 2 or 3 coordinates for ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, ctx);
    const _p$3 = ", got ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, a.len);
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson(_string_builder.val));
  }
  if (0 >= a.len) {
    $panic();
  }
  const _tmp$2 = a.buf[0];
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, ctx);
  const _p$2 = "[0]";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk16parse__fq2__json(_tmp$2, _string_builder.val);
  let x;
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    x = _ok._0;
  } else {
    return _bind$2;
  }
  if (1 >= a.len) {
    $panic();
  }
  const _tmp$3 = a.buf[1];
  const _string_builder$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$2, ctx);
  const _p$3 = "[1]";
  _string_builder$2.val = `${_string_builder$2.val}${_p$3}`;
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk16parse__fq2__json(_tmp$3, _string_builder$2.val);
  let y;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    y = _ok._0;
  } else {
    return _bind$3;
  }
  if (a.len === 3) {
    if (2 >= a.len) {
      $panic();
    }
    const _tmp$4 = a.buf[2];
    const _string_builder$3 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    _M0MPB13StringBuilder13write__objectGsE(_string_builder$3, ctx);
    const _p$4 = "[2]";
    _string_builder$3.val = `${_string_builder$3.val}${_p$4}`;
    const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk16parse__fq2__json(_tmp$4, _string_builder$3.val);
    let z;
    if (_bind$4.$tag === 1) {
      const _ok = _bind$4;
      z = _ok._0;
    } else {
      return _bind$4;
    }
    if (_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq28is__zero(z)) {
      return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine8identity());
    }
    if (_M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq2PB2Eq5equal(z, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23one())) {
      const _bind$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine8from__xy(x, y);
      let _tmp$5;
      if (_bind$5.$tag === 1) {
        const _ok = _bind$5;
        _tmp$5 = _ok._0;
      } else {
        return _bind$5;
      }
      return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_tmp$5);
    }
    const _p$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23inv(z);
    let z_inv;
    if (_p$5 === undefined) {
      z_inv = $panic();
    } else {
      const _p$6 = _p$5;
      z_inv = _p$6;
    }
    const z_inv2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(z_inv);
    const z_inv3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(z_inv2, z_inv);
    const _bind$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine8from__xy(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(x, z_inv2), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(y, z_inv3));
    let _tmp$5;
    if (_bind$5.$tag === 1) {
      const _ok = _bind$5;
      _tmp$5 = _ok._0;
    } else {
      return _bind$5;
    }
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_tmp$5);
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine18from__xy__or__zero(x, y);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk16parse__json__str(raw) {
  let _try_err;
  _L: {
    const _bind = _M0FPC14json13parse_2einner(new _M0TPC16string10StringView(raw, 0, raw.length), 128, false, false);
    let _tmp$2;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _tmp$2 = _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
    return new _M0DTPC16result6ResultGRPC14json4JsonRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_tmp$2);
  }
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$2 = "JSON parse error: ";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  _M0MPB13StringBuilder13write__objectGRPC14json10ParseErrorE(_string_builder, _try_err);
  return new _M0DTPC16result6ResultGRPC14json4JsonRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson(_string_builder.val));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk22vk__from__snarkjs__str(raw) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk16parse__json__str(raw);
  let _tmp$2;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    _tmp$2 = _ok._0;
  } else {
    return _bind;
  }
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14expect__object(_tmp$2, "verification_key");
  let m;
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    m = _ok._0;
  } else {
    return _bind$2;
  }
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk10get__field(m, "vk_alpha_1", "verification_key");
  let _tmp$3;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    _tmp$3 = _ok._0;
  } else {
    return _bind$3;
  }
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk31g1__from__snarkjs__json_2einner(_tmp$3, "vk_alpha_1");
  let alpha_g1;
  if (_bind$4.$tag === 1) {
    const _ok = _bind$4;
    alpha_g1 = _ok._0;
  } else {
    return _bind$4;
  }
  const _bind$5 = _M0FP215Sam_2dHui_2ddot9moon_2dzk10get__field(m, "vk_beta_2", "verification_key");
  let _tmp$4;
  if (_bind$5.$tag === 1) {
    const _ok = _bind$5;
    _tmp$4 = _ok._0;
  } else {
    return _bind$5;
  }
  const _bind$6 = _M0FP215Sam_2dHui_2ddot9moon_2dzk31g2__from__snarkjs__json_2einner(_tmp$4, "vk_beta_2");
  let beta_g2;
  if (_bind$6.$tag === 1) {
    const _ok = _bind$6;
    beta_g2 = _ok._0;
  } else {
    return _bind$6;
  }
  const _bind$7 = _M0FP215Sam_2dHui_2ddot9moon_2dzk10get__field(m, "vk_gamma_2", "verification_key");
  let _tmp$5;
  if (_bind$7.$tag === 1) {
    const _ok = _bind$7;
    _tmp$5 = _ok._0;
  } else {
    return _bind$7;
  }
  const _bind$8 = _M0FP215Sam_2dHui_2ddot9moon_2dzk31g2__from__snarkjs__json_2einner(_tmp$5, "vk_gamma_2");
  let gamma_g2;
  if (_bind$8.$tag === 1) {
    const _ok = _bind$8;
    gamma_g2 = _ok._0;
  } else {
    return _bind$8;
  }
  const _bind$9 = _M0FP215Sam_2dHui_2ddot9moon_2dzk10get__field(m, "vk_delta_2", "verification_key");
  let _tmp$6;
  if (_bind$9.$tag === 1) {
    const _ok = _bind$9;
    _tmp$6 = _ok._0;
  } else {
    return _bind$9;
  }
  const _bind$10 = _M0FP215Sam_2dHui_2ddot9moon_2dzk31g2__from__snarkjs__json_2einner(_tmp$6, "vk_delta_2");
  let delta_g2;
  if (_bind$10.$tag === 1) {
    const _ok = _bind$10;
    delta_g2 = _ok._0;
  } else {
    return _bind$10;
  }
  const _bind$11 = _M0FP215Sam_2dHui_2ddot9moon_2dzk10get__field(m, "IC", "verification_key");
  let _tmp$7;
  if (_bind$11.$tag === 1) {
    const _ok = _bind$11;
    _tmp$7 = _ok._0;
  } else {
    return _bind$11;
  }
  const _bind$12 = _M0FP215Sam_2dHui_2ddot9moon_2dzk13expect__array(_tmp$7, "verification_key.IC");
  let ic_json;
  if (_bind$12.$tag === 1) {
    const _ok = _bind$12;
    ic_json = _ok._0;
  } else {
    return _bind$12;
  }
  const ic = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE([], 0);
  let _tmp$8 = 0;
  while (true) {
    const i = _tmp$8;
    if (i < ic_json.len) {
      if (i < 0 || i >= ic_json.len) {
        $panic();
      }
      const _tmp$9 = ic_json.buf[i];
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$2 = "IC[";
      _string_builder.val = `${_string_builder.val}${_p$2}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder, i);
      const _p$3 = "]";
      _string_builder.val = `${_string_builder.val}${_p$3}`;
      const _bind$13 = _M0FP215Sam_2dHui_2ddot9moon_2dzk31g1__from__snarkjs__json_2einner(_tmp$9, _string_builder.val);
      let _tmp$10;
      if (_bind$13.$tag === 1) {
        const _ok = _bind$13;
        _tmp$10 = _ok._0;
      } else {
        return _bind$13;
      }
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(ic, _tmp$10);
      _tmp$8 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  if (ic.len === 0) {
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson("verification_key.IC cannot be empty"));
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(new _M0TP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKey(alpha_g1, beta_g2, gamma_g2, delta_g2, ic));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk25proof__from__snarkjs__str(raw) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk16parse__json__str(raw);
  let _tmp$2;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    _tmp$2 = _ok._0;
  } else {
    return _bind;
  }
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14expect__object(_tmp$2, "proof");
  let m;
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    m = _ok._0;
  } else {
    return _bind$2;
  }
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk10get__field(m, "pi_a", "proof");
  let _tmp$3;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    _tmp$3 = _ok._0;
  } else {
    return _bind$3;
  }
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk31g1__from__snarkjs__json_2einner(_tmp$3, "pi_a");
  let a;
  if (_bind$4.$tag === 1) {
    const _ok = _bind$4;
    a = _ok._0;
  } else {
    return _bind$4;
  }
  const _bind$5 = _M0FP215Sam_2dHui_2ddot9moon_2dzk10get__field(m, "pi_b", "proof");
  let _tmp$4;
  if (_bind$5.$tag === 1) {
    const _ok = _bind$5;
    _tmp$4 = _ok._0;
  } else {
    return _bind$5;
  }
  const _bind$6 = _M0FP215Sam_2dHui_2ddot9moon_2dzk31g2__from__snarkjs__json_2einner(_tmp$4, "pi_b");
  let b;
  if (_bind$6.$tag === 1) {
    const _ok = _bind$6;
    b = _ok._0;
  } else {
    return _bind$6;
  }
  const _bind$7 = _M0FP215Sam_2dHui_2ddot9moon_2dzk10get__field(m, "pi_c", "proof");
  let _tmp$5;
  if (_bind$7.$tag === 1) {
    const _ok = _bind$7;
    _tmp$5 = _ok._0;
  } else {
    return _bind$7;
  }
  const _bind$8 = _M0FP215Sam_2dHui_2ddot9moon_2dzk31g1__from__snarkjs__json_2einner(_tmp$5, "pi_c");
  let c;
  if (_bind$8.$tag === 1) {
    const _ok = _bind$8;
    c = _ok._0;
  } else {
    return _bind$8;
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk5ProofRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(new _M0TP215Sam_2dHui_2ddot9moon_2dzk5Proof(a, b, c));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr10from__u256(u) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563cmp(u, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus) >= 0) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "Fr element >= r: ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611to__decimal(u));
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FrRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error59Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidFieldElement(_string_builder.val));
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FrRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_M0FP215Sam_2dHui_2ddot9moon_2dzk9mont__mul(u, _M0FP215Sam_2dHui_2ddot9moon_2dzk6fr__r2, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus, _M0FP215Sam_2dHui_2ddot9moon_2dzk7fr__inv)));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__str(s) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__str(s);
  let _tmp$2;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    _tmp$2 = _ok._0;
  } else {
    return _bind;
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr10from__u256(_tmp$2);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk34public__inputs__from__snarkjs__str(raw) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk16parse__json__str(raw);
  let _tmp$2;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    _tmp$2 = _ok._0;
  } else {
    return _bind;
  }
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk13expect__array(_tmp$2, "public");
  let arr;
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    arr = _ok._0;
  } else {
    return _bind$2;
  }
  const out = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrE([], 0);
  let _tmp$3 = 0;
  while (true) {
    const i = _tmp$3;
    if (i < arr.len) {
      if (i < 0 || i >= arr.len) {
        $panic();
      }
      const _tmp$4 = arr.buf[i];
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$2 = "public[";
      _string_builder.val = `${_string_builder.val}${_p$2}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder, i);
      const _p$3 = "]";
      _string_builder.val = `${_string_builder.val}${_p$3}`;
      const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14expect__string(_tmp$4, _string_builder.val);
      let _tmp$5;
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        _tmp$5 = _ok._0;
      } else {
        return _bind$3;
      }
      const _bind$4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__str(_tmp$5);
      let _tmp$6;
      if (_bind$4.$tag === 1) {
        const _ok = _bind$4;
        _tmp$6 = _ok._0;
      } else {
        return _bind$4;
      }
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(out, _tmp$6);
      _tmp$3 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(out);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk14multi__pairing(pairs) {
  return _M0FP215Sam_2dHui_2ddot9moon_2dzk21final__exponentiation(_M0FP215Sam_2dHui_2ddot9moon_2dzk12miller__loop(pairs));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq127is__one(self) {
  return _M0IP215Sam_2dHui_2ddot9moon_2dzk4Fq12PB2Eq5equal(self, _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq123one());
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk21multi__pairing__check(pairs) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk4Fq127is__one(_M0FP215Sam_2dHui_2ddot9moon_2dzk14multi__pairing(pairs));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine3neg(self) {
  return self.infinity ? self : new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G1Affine(self.x, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3neg(self.y), false);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G1Projective(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp4zero(), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3oneN6recordS2855, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp4zero());
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine14to__projective(self) {
  return self.infinity ? _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity() : new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G1Projective(self.x, self.y, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3oneN6recordS2855);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective12is__identity(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8is__zero(self.z);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective6double(self) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective12is__identity(self) || _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp8is__zero(self.y)) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity();
  }
  const a = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(self.x);
  const b = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(self.y);
  const c = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(b);
  const d = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(self.x, b)), a), c));
  const e = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(a), a);
  const f = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(e);
  const x3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(f, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(d));
  const c8 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(c)));
  const y3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(e, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(d, x3)), c8);
  const z3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.y, self.z));
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G1Projective(x3, y3, z3);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(self, other) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective12is__identity(self)) {
    return other;
  }
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective12is__identity(other)) {
    return self;
  }
  const z1z1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(self.z);
  const z2z2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(other.z);
  const u1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.x, z2z2);
  const u2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(other.x, z1z1);
  const s1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.y, other.z), z2z2);
  const s2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(other.y, self.z), z1z1);
  if (_M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB2Eq5equal(u1, u2)) {
    if (_M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB2Eq5equal(s1, s2)) {
      return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective6double(self);
    } else {
      return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity();
    }
  }
  const h = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(u2, u1);
  const i = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(h));
  const j = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(h, i);
  const r = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(s2, s1));
  const v = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(u1, i);
  const x3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(r), j), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(v));
  const y3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(r, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(v, x3)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(s1, j)));
  const z3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(self.z, other.z)), z1z1), z2z2), h);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G1Projective(x3, y3, z3);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective17scalar__mul__u256(self, s) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective12is__identity(self) || BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, s.l0 | s.l1) | s.l2) | s.l3)) === BigInt.asUintN(64, 0n)) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity();
  }
  const table = $make_array_len_and_init(16, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity());
  if (1 >>> 0 < table.length) {
    table[1] = self;
  } else {
    $oob();
  }
  let _tmp$2 = 2;
  while (true) {
    const i = _tmp$2;
    if (i < 16) {
      const _tmp$3 = i - 1 | 0;
      if (i >>> 0 < table.length) {
        table[i] = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(_tmp$3 >>> 0 < table.length ? table[_tmp$3] : $oob(), self);
      } else {
        $oob();
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity();
  const limbs = [s.l3, s.l2, s.l1, s.l0];
  let started = false;
  let _tmp$3 = 0;
  while (true) {
    const li = _tmp$3;
    if (li < 4) {
      const v = li >>> 0 < limbs.length ? limbs[li] : $oob();
      let _tmp$4 = 60;
      while (true) {
        const sh = _tmp$4;
        if (sh >= 0) {
          if (started) {
            acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective6double(acc))));
          }
          const w = Number(BigInt.asIntN(32, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, v) >> BigInt(sh & 63)) & 15n))) | 0;
          if (w !== 0) {
            acc = started ? _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(acc, w >>> 0 < table.length ? table[w] : $oob()) : w >>> 0 < table.length ? table[w] : $oob();
            started = true;
          }
          _tmp$4 = sh - 4 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$3 = li + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return acc;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective11scalar__mul(self, s) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective17scalar__mul__u256(self, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8to__u256(s));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(self, s) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective11scalar__mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine14to__projective(self), s);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(self) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3inv(self.z);
  if (_bind === undefined) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine8identity();
  } else {
    const _Some = _bind;
    const _z_inv = _Some;
    const z_inv2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(_z_inv);
    const z_inv3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(z_inv2, _z_inv);
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G1Affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.x, z_inv2), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.y, z_inv3), false);
  }
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk15groth16__verify(vk, public_inputs, proof) {
  if ((public_inputs.len + 1 | 0) !== vk.ic.len) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "public input count ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, public_inputs.len);
    const _p$3 = " does not match vk.ic.length() - 1 = ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, vk.ic.len - 1 | 0);
    return new _M0DTPC16result6ResultGbRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidProof(_string_builder.val));
  }
  if (!_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine13is__on__curve(proof.a) || (!_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine13is__on__curve(proof.c) || !_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine16is__in__subgroup(proof.b))) {
    return new _M0DTPC16result6ResultGbRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(false);
  }
  const _bind = vk.ic;
  if (0 >= _bind.len) {
    $panic();
  }
  let vk_x = _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine14to__projective(_bind.buf[0]);
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < public_inputs.len) {
      const _tmp$3 = vk_x;
      const _bind$2 = vk.ic;
      const _bind$3 = i + 1 | 0;
      if (_bind$3 < 0 || _bind$3 >= _bind$2.len) {
        $panic();
      }
      const _tmp$4 = _bind$2.buf[_bind$3];
      if (i < 0 || i >= public_inputs.len) {
        $panic();
      }
      vk_x = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(_tmp$3, _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(_tmp$4, public_inputs.buf[i]));
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGbRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0FP215Sam_2dHui_2ddot9moon_2dzk21multi__pairing__check(new _M0TPB5ArrayGURP215Sam_2dHui_2ddot9moon_2dzk8G1AffineRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineEE([{ _0: _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine3neg(proof.a), _1: proof.b }, { _0: vk.alpha_g1, _1: vk.beta_g2 }, { _0: _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(vk_x), _1: vk.gamma_g2 }, { _0: proof.c, _1: vk.delta_g2 }], 4)));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4R1cs14check__witness(self, witness) {
  if (witness.len !== self.num_wires) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "witness length ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, witness.len);
    const _p$3 = " != num_wires ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, self.num_wires);
    return new _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidR1cs(_string_builder.val));
  }
  if (0 >= witness.len) {
    $panic();
  }
  if (_M0IP016_24default__implPB2Eq10not__equalGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(witness.buf[0], _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271)) {
    return new _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error61Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eUnsatisfiedConstraint("wire 0 must equal 1"));
  }
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < self.constraints.len) {
      const _bind = self.constraints;
      if (i < 0 || i >= _bind.len) {
        $panic();
      }
      const con = _bind.buf[i];
      const lhs = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4eval(con.a, witness), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4eval(con.b, witness));
      const rhs = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4eval(con.c, witness);
      if (_M0IP016_24default__implPB2Eq10not__equalGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(lhs, rhs)) {
        const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        const _p$2 = "constraint #";
        _string_builder.val = `${_string_builder.val}${_p$2}`;
        _M0MPB13StringBuilder13write__objectGiE(_string_builder, i);
        const _p$3 = " (";
        _string_builder.val = `${_string_builder.val}${_p$3}`;
        _M0MPB13StringBuilder13write__objectGsE(_string_builder, con.label);
        const _p$4 = ") failed: ";
        _string_builder.val = `${_string_builder.val}${_p$4}`;
        _M0MPB13StringBuilder13write__objectGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(_string_builder, lhs);
        const _p$5 = " != ";
        _string_builder.val = `${_string_builder.val}${_p$5}`;
        _M0MPB13StringBuilder13write__objectGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(_string_builder, rhs);
        return new _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error61Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eUnsatisfiedConstraint(_string_builder.val));
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(undefined);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4R1cs13is__satisfied(self, witness) {
  let _try_err;
  _L: {
    const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4R1cs14check__witness(self, witness);
    if (_bind.$tag === 1) {
      const _ok = _bind;
      _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
    return true;
  }
  return false;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk4R1cs14public__inputs(self, witness) {
  const out = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrE([], 0);
  let _tmp$2 = 1;
  while (true) {
    const i = _tmp$2;
    if (i <= self.num_public) {
      if (i < 0 || i >= witness.len) {
        $panic();
      }
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(out, witness.buf[i]);
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return out;
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk19build__run__summary(r1cs, witness, verified) {
  const pubs = new _M0TPB5ArrayGsE([], 0);
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4R1cs14public__inputs(r1cs, witness);
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$2) {
      const x = _bind$3[_];
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(pubs, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr11to__decimal(x));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk12ZkRunSummary(r1cs.name, r1cs.num_wires, r1cs.num_public, r1cs.constraints.len, _M0MP215Sam_2dHui_2ddot9moon_2dzk4R1cs13is__satisfied(r1cs, witness), verified, pubs);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__report__text(s) {
  const status = s.proof_verified ? "PASS" : "FAIL";
  const sat = s.witness_satisfied ? "SATISFIED" : "UNSATISFIED";
  const pub_str = _M0MPC15array5Array4joinGsE(s.public_inputs, _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__report__textN6recordS3301);
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$2 = "Circuit: ";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, s.circuit);
  const _p$3 = "\nWires: ";
  _string_builder.val = `${_string_builder.val}${_p$3}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, s.num_wires);
  const _p$4 = " (public: ";
  _string_builder.val = `${_string_builder.val}${_p$4}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, s.num_public);
  const _p$5 = ")\nConstraints: ";
  _string_builder.val = `${_string_builder.val}${_p$5}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, s.num_constraints);
  const _p$6 = "\nWitness: ";
  _string_builder.val = `${_string_builder.val}${_p$6}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, sat);
  const _p$7 = "\nPublic inputs: [";
  _string_builder.val = `${_string_builder.val}${_p$7}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, pub_str);
  const _p$8 = "]\nGroth16 Verify: ";
  _string_builder.val = `${_string_builder.val}${_p$8}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, status);
  return _string_builder.val;
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk24render__report__markdown(s) {
  const status = s.proof_verified ? "PASS" : "FAIL";
  const pub_str = _M0MPC15array5Array4joinGsE(s.public_inputs, _M0FP215Sam_2dHui_2ddot9moon_2dzk24render__report__markdownN6recordS3307);
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  const _p$2 = "| Field | Value |\n| --- | --- |\n| Circuit | `";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, s.circuit);
  const _p$3 = "` |\n| Wires | ";
  _string_builder.val = `${_string_builder.val}${_p$3}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, s.num_wires);
  const _p$4 = " (public: ";
  _string_builder.val = `${_string_builder.val}${_p$4}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, s.num_public);
  const _p$5 = ") |\n| Constraints | ";
  _string_builder.val = `${_string_builder.val}${_p$5}`;
  _M0MPB13StringBuilder13write__objectGiE(_string_builder, s.num_constraints);
  const _p$6 = " |\n| Witness Satisfied | ";
  _string_builder.val = `${_string_builder.val}${_p$6}`;
  _M0MPB13StringBuilder13write__objectGbE(_string_builder, s.witness_satisfied);
  const _p$7 = " |\n| Public Inputs | `[";
  _string_builder.val = `${_string_builder.val}${_p$7}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, pub_str);
  const _p$8 = "]` |\n| Groth16 Verify | **";
  _string_builder.val = `${_string_builder.val}${_p$8}`;
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, status);
  const _p$9 = "** |";
  _string_builder.val = `${_string_builder.val}${_p$9}`;
  return _string_builder.val;
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__report__json(s) {
  const pubs = new _M0TPB5ArrayGRPC14json4JsonE([], 0);
  const _bind = s.public_inputs;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$2) {
      const p = _bind$3[_];
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(pubs, new _M0DTPC14json4Json6String(p));
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _p$2 = s.circuit;
  const _tmp$3 = { _0: "circuit", _1: new _M0DTPC14json4Json6String(_p$2) };
  const _p$3 = s.num_wires + 0;
  const _p$4 = undefined;
  const _tmp$4 = { _0: "num_wires", _1: new _M0DTPC14json4Json6Number(_p$3, _p$4) };
  const _p$5 = s.num_public + 0;
  const _p$6 = undefined;
  const _tmp$5 = { _0: "num_public", _1: new _M0DTPC14json4Json6Number(_p$5, _p$6) };
  const _p$7 = s.num_constraints + 0;
  const _p$8 = undefined;
  const _tmp$6 = { _0: "num_constraints", _1: new _M0DTPC14json4Json6Number(_p$7, _p$8) };
  const _p$9 = s.witness_satisfied;
  const _tmp$7 = { _0: "witness_satisfied", _1: _p$9 ? _M0DTPC14json4Json4True__ : _M0DTPC14json4Json5False__ };
  const _p$10 = s.proof_verified;
  const _bind$4 = [_tmp$3, _tmp$4, _tmp$5, _tmp$6, _tmp$7, { _0: "proof_verified", _1: _p$10 ? _M0DTPC14json4Json4True__ : _M0DTPC14json4Json5False__ }, { _0: "public_inputs", _1: new _M0DTPC14json4Json5Array(pubs) }];
  const obj = _M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind$4, 0, 7), undefined);
  return new _M0DTPC14json4Json6Object(obj);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4zero() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination(new _M0TPB5ArrayGUiRP215Sam_2dHui_2ddot9moon_2dzk2FrEE([], 0));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(wire) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination(new _M0TPB5ArrayGUiRP215Sam_2dHui_2ddot9moon_2dzk2FrEE([{ _0: wire, _1: _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271 }], 1));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8is__zero(self) {
  const _p$2 = self.v;
  return BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, _p$2.l0 | _p$2.l1) | _p$2.l2) | _p$2.l3)) === BigInt.asUintN(64, 0n);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(c) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8is__zero(c) ? new _M0TP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination(new _M0TPB5ArrayGUiRP215Sam_2dHui_2ddot9moon_2dzk2FrEE([], 0)) : new _M0TP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination(new _M0TPB5ArrayGUiRP215Sam_2dHui_2ddot9moon_2dzk2FrEE([{ _0: 0, _1: c }], 1));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(self, wire, coeff) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8is__zero(coeff)) {
    return self;
  }
  const next = _M0MPC15array5Array4copyGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(self.terms);
  _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(next, { _0: wire, _1: coeff });
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination(next);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3neg(self) {
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8is__zero(self)) {
    return self;
  } else {
    const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611sub__borrow(_M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus, self.v);
    const _diff = _bind._1;
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_diff);
  }
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination7sub__lc(self, other) {
  const next = _M0MPC15array5Array4copyGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(self.terms);
  const _bind = other.terms;
  const _bind$2 = _bind.len;
  const _bind$3 = _bind.buf;
  let _tmp$2 = 0;
  while (true) {
    const _ = _tmp$2;
    if (_ < _bind$2) {
      const t = _bind$3[_];
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(next, { _0: t._0, _1: _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3neg(t._1) });
      _tmp$2 = _ + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination(next);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder3new(name) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder(name, 0, false, new _M0TPB5ArrayGsE(["one"], 1), new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrE([_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271], 1), new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk10ConstraintE([], 0));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder13alloc__public(self, name, value) {
  if (self.has_private) {
    return new _M0DTPC16result6ResultGiRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidR1cs("cannot allocate public wire after private wires"));
  }
  const idx = self.wire_names.len;
  _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self.wire_names, name);
  _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self.witness, value);
  self.num_public = self.num_public + 1 | 0;
  return new _M0DTPC16result6ResultGiRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(idx);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(self, name, value) {
  self.has_private = true;
  const idx = self.wire_names.len;
  _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self.wire_names, name);
  _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self.witness, value);
  return idx;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(self, a, b, c, label) {
  let lbl;
  if (label.length === 0) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "c";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, self.constraints.len);
    lbl = _string_builder.val;
  } else {
    lbl = label;
  }
  _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(self.constraints, new _M0TP215Sam_2dHui_2ddot9moon_2dzk10Constraint(a, b, c, lbl));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder5build(self) {
  const r1cs = new _M0TP215Sam_2dHui_2ddot9moon_2dzk4R1cs(self.name, self.num_public, self.wire_names.len, _M0MPC15array5Array4copyGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(self.wire_names), _M0MPC15array5Array4copyGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(self.constraints));
  return { _0: r1cs, _1: _M0MPC15array5Array4copyGRP215Sam_2dHui_2ddot9moon_2dzk2FrE(self.witness) };
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__u64(x) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_M0FP215Sam_2dHui_2ddot9moon_2dzk9mont__mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__u64(x), _M0FP215Sam_2dHui_2ddot9moon_2dzk6fr__r2, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus, _M0FP215Sam_2dHui_2ddot9moon_2dzk7fr__inv));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr6square(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(self, self);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk11mimc7__hash(x_in, key) {
  let x = x_in;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < _M0FP215Sam_2dHui_2ddot9moon_2dzk23mimc7__round__constants.length) {
      const t = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(x, key), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__u64(i >>> 0 < _M0FP215Sam_2dHui_2ddot9moon_2dzk23mimc7__round__constants.length ? _M0FP215Sam_2dHui_2ddot9moon_2dzk23mimc7__round__constants[i] : $oob()));
      const t2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr6square(t);
      const t4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr6square(t2);
      const t6 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(t4, t2);
      x = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(t6, t);
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(x, key);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk18add__mimc7__gadget(b, x_wire, k_wire, prefix) {
  let cur_wire = x_wire;
  const _bind = b.witness;
  if (x_wire < 0 || x_wire >= _bind.len) {
    $panic();
  }
  let cur_val = _bind.buf[x_wire];
  const _bind$2 = b.witness;
  if (k_wire < 0 || k_wire >= _bind$2.len) {
    $panic();
  }
  const k_val = _bind$2.buf[k_wire];
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < _M0FP215Sam_2dHui_2ddot9moon_2dzk23mimc7__round__constants.length) {
      const ci = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__u64(i >>> 0 < _M0FP215Sam_2dHui_2ddot9moon_2dzk23mimc7__round__constants.length ? _M0FP215Sam_2dHui_2ddot9moon_2dzk23mimc7__round__constants[i] : $oob());
      const t_val = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(cur_val, k_val), ci);
      const t2_val = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr6square(t_val);
      const t4_val = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr6square(t2_val);
      const t6_val = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(t4_val, t2_val);
      const t7_val = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(t6_val, t_val);
      const t_lc = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(cur_wire), k_wire, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), 0, ci);
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0MPB13StringBuilder13write__objectGsE(_string_builder, prefix);
      const _p$2 = "_r";
      _string_builder.val = `${_string_builder.val}${_p$2}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder, i);
      const _p$3 = "_t2";
      _string_builder.val = `${_string_builder.val}${_p$3}`;
      const t2_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, _string_builder.val, t2_val);
      const _tmp$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(t2_w);
      const _string_builder$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$2, prefix);
      const _p$4 = "_r";
      _string_builder$2.val = `${_string_builder$2.val}${_p$4}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$2, i);
      const _p$5 = "_sq1";
      _string_builder$2.val = `${_string_builder$2.val}${_p$5}`;
      _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, t_lc, t_lc, _tmp$3, _string_builder$2.val);
      const _string_builder$3 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$3, prefix);
      const _p$6 = "_r";
      _string_builder$3.val = `${_string_builder$3.val}${_p$6}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$3, i);
      const _p$7 = "_t4";
      _string_builder$3.val = `${_string_builder$3.val}${_p$7}`;
      const t4_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, _string_builder$3.val, t4_val);
      const _tmp$4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(t2_w);
      const _tmp$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(t2_w);
      const _tmp$6 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(t4_w);
      const _string_builder$4 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$4, prefix);
      const _p$8 = "_r";
      _string_builder$4.val = `${_string_builder$4.val}${_p$8}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$4, i);
      const _p$9 = "_sq2";
      _string_builder$4.val = `${_string_builder$4.val}${_p$9}`;
      _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _tmp$4, _tmp$5, _tmp$6, _string_builder$4.val);
      const _string_builder$5 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$5, prefix);
      const _p$10 = "_r";
      _string_builder$5.val = `${_string_builder$5.val}${_p$10}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$5, i);
      const _p$11 = "_t6";
      _string_builder$5.val = `${_string_builder$5.val}${_p$11}`;
      const t6_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, _string_builder$5.val, t6_val);
      const _tmp$7 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(t4_w);
      const _tmp$8 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(t2_w);
      const _tmp$9 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(t6_w);
      const _string_builder$6 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$6, prefix);
      const _p$12 = "_r";
      _string_builder$6.val = `${_string_builder$6.val}${_p$12}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$6, i);
      const _p$13 = "_mul6";
      _string_builder$6.val = `${_string_builder$6.val}${_p$13}`;
      _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _tmp$7, _tmp$8, _tmp$9, _string_builder$6.val);
      const _string_builder$7 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$7, prefix);
      const _p$14 = "_r";
      _string_builder$7.val = `${_string_builder$7.val}${_p$14}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$7, i);
      const _p$15 = "_t7";
      _string_builder$7.val = `${_string_builder$7.val}${_p$15}`;
      const t7_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, _string_builder$7.val, t7_val);
      const _tmp$10 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(t6_w);
      const _tmp$11 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(t7_w);
      const _string_builder$8 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$8, prefix);
      const _p$16 = "_r";
      _string_builder$8.val = `${_string_builder$8.val}${_p$16}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$8, i);
      const _p$17 = "_mul7";
      _string_builder$8.val = `${_string_builder$8.val}${_p$17}`;
      _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _tmp$10, t_lc, _tmp$11, _string_builder$8.val);
      cur_wire = t7_w;
      cur_val = t7_val;
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const out_val = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(cur_val, k_val);
  const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder13write__objectGsE(_string_builder, prefix);
  const _p$2 = "_out";
  _string_builder.val = `${_string_builder.val}${_p$2}`;
  const out_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, _string_builder.val, out_val);
  const _tmp$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(cur_wire), k_wire, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271);
  const _tmp$4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271);
  const _tmp$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(out_w);
  const _string_builder$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
  _M0MPB13StringBuilder13write__objectGsE(_string_builder$2, prefix);
  const _p$3 = "_final";
  _string_builder$2.val = `${_string_builder$2.val}${_p$3}`;
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _tmp$3, _tmp$4, _tmp$5, _string_builder$2.val);
  return out_w;
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk14circuit__cubic(x) {
  const x2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr6square(x);
  const x3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(x2, x);
  const y = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(x3, x), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__u64(5n));
  const b = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder3new("cubic");
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder13alloc__public(b, "y", y);
  let y_w;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    y_w = _ok._0;
  } else {
    return _bind;
  }
  const x_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "x", x);
  const x2_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "x2", x2);
  const x3_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "x3", x3);
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(x_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(x_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(x2_w), "x_sq");
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(x2_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(x_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(x3_w), "x_cube");
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(x3_w), x_w, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), 0, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__u64(5n)), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(y_w), "cubic_eq");
  return new _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder5build(b));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3pow(self, exp) {
  let res = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271;
  let base = self;
  const bits = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611bit__length(exp);
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < bits) {
      if (_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563bit(exp, i)) {
        res = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(res, base);
      }
      base = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr6square(base);
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return res;
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8is__zero(self) ? undefined : _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3pow(self, _M0FP215Sam_2dHui_2ddot9moon_2dzk12fr__minus__2);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3sub(self, other) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611sub__borrow(self.v, other.v);
  const _borrow = _bind._0;
  const _diff = _bind._1;
  if (BigInt.asUintN(64, _borrow) === BigInt.asUintN(64, 0n)) {
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_diff);
  } else {
    const _bind$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25610add__carry(_diff, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus);
    const _wrapped = _bind$2._0;
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_wrapped);
  }
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk15circuit__factor(a, b_val) {
  const n = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(a, b_val);
  const a_m1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3sub(a, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271);
  const b_m1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3sub(b_val, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271);
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(a_m1);
  let a_inv;
  if (_bind === undefined) {
    return new _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput("factor a must not equal 1"));
  } else {
    const _Some = _bind;
    a_inv = _Some;
  }
  const _bind$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(b_m1);
  let b_inv;
  if (_bind$2 === undefined) {
    return new _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput("factor b must not equal 1"));
  } else {
    const _Some = _bind$2;
    b_inv = _Some;
  }
  const builder = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder3new("factor");
  const _bind$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder13alloc__public(builder, "n", n);
  let n_w;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    n_w = _ok._0;
  } else {
    return _bind$3;
  }
  const a_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(builder, "a", a);
  const b_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(builder, "b", b_val);
  const a_inv_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(builder, "a_m1_inv", a_inv);
  const b_inv_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(builder, "b_m1_inv", b_inv);
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(builder, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(a_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(b_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(n_w), "a_mul_b");
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(builder, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(a_w), 0, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3neg(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271)), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(a_inv_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), "a_neq_1");
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(builder, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(b_w), 0, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3neg(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271)), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(b_inv_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), "b_neq_1");
  return new _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder5build(builder));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk14circuit__mimc7(preimage, key) {
  const digest = _M0FP215Sam_2dHui_2ddot9moon_2dzk11mimc7__hash(preimage, key);
  const b = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder3new("mimc7");
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder13alloc__public(b, "digest", digest);
  let d_w;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    d_w = _ok._0;
  } else {
    return _bind;
  }
  const p_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "preimage", preimage);
  const k_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "key", key);
  const out_w = _M0FP215Sam_2dHui_2ddot9moon_2dzk18add__mimc7__gadget(b, p_w, k_w, "mimc");
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(out_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(d_w), "digest_eq");
  return new _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder5build(b));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk21circuit__merkle__mimc(leaf, sibling0, dir0, sibling1, dir1) {
  const d0 = dir0 ? _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271 : _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero();
  const d1 = dir1 ? _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271 : _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero();
  let l0;
  let r0;
  _L: {
    if (dir0) {
      l0 = sibling0;
      r0 = leaf;
      break _L;
    } else {
      l0 = leaf;
      r0 = sibling0;
      break _L;
    }
  }
  const mid = _M0FP215Sam_2dHui_2ddot9moon_2dzk11mimc7__hash(l0, r0);
  let l1;
  let r1;
  _L$2: {
    if (dir1) {
      l1 = sibling1;
      r1 = mid;
      break _L$2;
    } else {
      l1 = mid;
      r1 = sibling1;
      break _L$2;
    }
  }
  const root = _M0FP215Sam_2dHui_2ddot9moon_2dzk11mimc7__hash(l1, r1);
  const b = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder3new("merkle_mimc");
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder13alloc__public(b, "root", root);
  let root_w;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    root_w = _ok._0;
  } else {
    return _bind;
  }
  const leaf_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "leaf", leaf);
  const s0_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "sibling0", sibling0);
  const d0_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "dir0", d0);
  const s1_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "sibling1", sibling1);
  const d1_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "dir1", d1);
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(d0_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination7sub__lc(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(d0_w)), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4zero(), "dir0_bool");
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(d1_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination7sub__lc(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(d1_w)), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4zero(), "dir1_bool");
  const l0_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "left0", l0);
  const r0_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "right0", r0);
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(d0_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination7sub__lc(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(s0_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(leaf_w)), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination7sub__lc(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(l0_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(leaf_w)), "swap0_left");
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination7sub__lc(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(leaf_w), s0_w, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(l0_w)), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(r0_w), "swap0_right");
  const mid_w = _M0FP215Sam_2dHui_2ddot9moon_2dzk18add__mimc7__gadget(b, l0_w, r0_w, "lvl0");
  const l1_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "left1", l1);
  const r1_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "right1", r1);
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(d1_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination7sub__lc(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(s1_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(mid_w)), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination7sub__lc(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(l1_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(mid_w)), "swap1_left");
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination7sub__lc(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(mid_w), s1_w, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(l1_w)), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(r1_w), "swap1_right");
  const calc_root_w = _M0FP215Sam_2dHui_2ddot9moon_2dzk18add__mimc7__gadget(b, l1_w, r1_w, "lvl1");
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(calc_root_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(root_w), "root_eq");
  return new _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder5build(b));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr6double(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(self, self);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk15circuit__range8(value, salt) {
  if (value < 0 || value > 255) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "range8 value must be in 0..255, got ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, value);
    return new _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput(_string_builder.val));
  }
  const v_fr = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__u64(BigInt.asUintN(64, BigInt(value)));
  const commit = _M0FP215Sam_2dHui_2ddot9moon_2dzk11mimc7__hash(v_fr, salt);
  const b = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder3new("range8");
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder13alloc__public(b, "commit", commit);
  let c_w;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    c_w = _ok._0;
  } else {
    return _bind;
  }
  const v_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "value", v_fr);
  const s_w = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, "salt", salt);
  let sum_lc = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4zero();
  let pow2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < 8) {
      const bit_val = (value >> i & 1) === 1 ? _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271 : _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero();
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$2 = "bit_";
      _string_builder.val = `${_string_builder.val}${_p$2}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder, i);
      const bw = _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder14alloc__private(b, _string_builder.val, bit_val);
      const _tmp$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(bw);
      const _tmp$4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination7sub__lc(_M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(bw));
      const _tmp$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4zero();
      const _string_builder$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$3 = "bit_";
      _string_builder$2.val = `${_string_builder$2.val}${_p$3}`;
      _M0MPB13StringBuilder13write__objectGiE(_string_builder$2, i);
      const _p$4 = "_bool";
      _string_builder$2.val = `${_string_builder$2.val}${_p$4}`;
      _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _tmp$3, _tmp$4, _tmp$5, _string_builder$2.val);
      sum_lc = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination9add__term(sum_lc, bw, pow2);
      pow2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr6double(pow2);
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, sum_lc, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(v_w), "bit_decomp");
  const out_w = _M0FP215Sam_2dHui_2ddot9moon_2dzk18add__mimc7__gadget(b, v_w, s_w, "commit");
  _M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder15enforce_2einner(b, _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(out_w), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination11from__const(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271), _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination10from__wire(c_w), "commit_eq");
  return new _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk4R1csRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrEERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk11R1csBuilder5build(b));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr15from__u256__mod(u) {
  let cur = u;
  while (true) {
    if (_M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563cmp(cur, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus) >= 0) {
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25611sub__borrow(cur, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus);
      const _sub = _bind._1;
      cur = _sub;
      continue;
    } else {
      break;
    }
  }
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk2Fr(_M0FP215Sam_2dHui_2ddot9moon_2dzk9mont__mul(cur, _M0FP215Sam_2dHui_2ddot9moon_2dzk6fr__r2, _M0FP215Sam_2dHui_2ddot9moon_2dzk11fr__modulus, _M0FP215Sam_2dHui_2ddot9moon_2dzk7fr__inv));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10add__mixed(self, other) {
  if (other.infinity) {
    return self;
  }
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective12is__identity(self)) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine14to__projective(other);
  }
  const z1z1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(self.z);
  const u2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(other.x, z1z1);
  const s2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(other.y, self.z), z1z1);
  if (_M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB2Eq5equal(self.x, u2)) {
    if (_M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB2Eq5equal(self.y, s2)) {
      return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective6double(self);
    } else {
      return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity();
    }
  }
  const h = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(u2, self.x);
  const hh = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(h);
  const i = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(hh));
  const j = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(h, i);
  const r = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(s2, self.y));
  const v = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.x, i);
  const x3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(r), j), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(v));
  const y3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(r, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(v, x3)), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6double(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3mul(self.y, j)));
  const z3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp6square(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3add(self.z, h)), z1z1), hh);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G1Projective(x3, y3, z3);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk5Proof3new(a, b, c) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk5Proof(a, b, c);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng3new(seed) {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk7SeedRng(BigInt.asUintN(64, seed ^ 11400714819323198485n));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng9next__u64(self) {
  self.state = BigInt.asUintN(64, self.state + 11400714819323198485n);
  let z = self.state;
  z = BigInt.asUintN(64, BigInt.asUintN(64, z ^ BigInt.asUintN(64, BigInt.asUintN(64, z) >> BigInt(30 & 63))) * 13787848793156543929n);
  z = BigInt.asUintN(64, BigInt.asUintN(64, z ^ BigInt.asUintN(64, BigInt.asUintN(64, z) >> BigInt(27 & 63))) * 10723151780598845931n);
  return BigInt.asUintN(64, z ^ BigInt.asUintN(64, BigInt.asUintN(64, z) >> BigInt(31 & 63)));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng17next__nonzero__fr(self) {
  let _tmp$2 = 0;
  while (true) {
    const _attempt = _tmp$2;
    if (_attempt < 16) {
      const u = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2563new(_M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng9next__u64(self), _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng9next__u64(self), _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng9next__u64(self), BigInt.asUintN(64, _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng9next__u64(self) & 2305843009213693951n));
      const f = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr15from__u256__mod(u);
      if (!_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8is__zero(f)) {
        return f;
      }
      _tmp$2 = _attempt + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__u64(7n);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk20next__power__of__two(n) {
  let p = 1;
  let log_p = 0;
  while (true) {
    if (p < n) {
      p = p << 1;
      log_p = log_p + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return { _0: p, _1: log_p };
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr15root__of__unity(log_n) {
  if (log_n < 0 || log_n > 28) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "FFT log_n must be in 0..28, got ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, log_n);
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FrRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput(_string_builder.val));
  }
  let w = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr15root__of__unityN6recordS3534;
  let k = 28;
  while (true) {
    if (k > log_n) {
      w = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr6square(w);
      k = k - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk2FrRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(w);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine9generator() {
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G1Affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3oneN6recordS2855, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp9from__u64(2n), false);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp13from__decimal(s) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4U25613from__decimal(s);
  let _tmp$2;
  if (_bind.$tag === 1) {
    const _ok = _bind;
    _tmp$2 = _ok._0;
  } else {
    return _bind;
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp10from__u256(_tmp$2);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine9generator() {
  let x_c0;
  let _try_err;
  _L: {
    _L$2: {
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp13from__decimal("10857046999023057135944570762232829481370756359578518086990519993285655852781");
      if (_bind.$tag === 1) {
        const _ok = _bind;
        x_c0 = _ok._0;
      } else {
        const _err = _bind;
        _try_err = _err._0;
        break _L$2;
      }
      break _L;
    }
    x_c0 = $panic();
  }
  let x_c1;
  let _try_err$2;
  _L$2: {
    _L$3: {
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp13from__decimal("11559732032986387107991004021392285783925812861821192530917403151452391805634");
      if (_bind.$tag === 1) {
        const _ok = _bind;
        x_c1 = _ok._0;
      } else {
        const _err = _bind;
        _try_err$2 = _err._0;
        break _L$3;
      }
      break _L$2;
    }
    x_c1 = $panic();
  }
  let y_c0;
  let _try_err$3;
  _L$3: {
    _L$4: {
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp13from__decimal("8495653923123431417604973247489272438418190587263600148770280649306958101930");
      if (_bind.$tag === 1) {
        const _ok = _bind;
        y_c0 = _ok._0;
      } else {
        const _err = _bind;
        _try_err$3 = _err._0;
        break _L$4;
      }
      break _L$3;
    }
    y_c0 = $panic();
  }
  let y_c1;
  let _try_err$4;
  _L$4: {
    _L$5: {
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp13from__decimal("4082367875863433681332203403145435568316851327593401208105741076214120093531");
      if (_bind.$tag === 1) {
        const _ok = _bind;
        y_c1 = _ok._0;
      } else {
        const _err = _bind;
        _try_err$4 = _err._0;
        break _L$5;
      }
      break _L$4;
    }
    y_c1 = $panic();
  }
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G2Affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23new(x_c0, x_c1), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23new(y_c0, y_c1), false);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective11scalar__mul(self, s) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective17scalar__mul__u256(self, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8to__u256(s));
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine11scalar__mul(self, s) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective11scalar__mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine14to__projective(self), s);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective10to__affine(self) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23inv(self.z);
  if (_bind === undefined) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine8identity();
  } else {
    const _Some = _bind;
    const _z_inv = _Some;
    const z_inv2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(_z_inv);
    const z_inv3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(z_inv2, _z_inv);
    return new _M0TP215Sam_2dHui_2ddot9moon_2dzk8G2Affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.x, z_inv2), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.y, z_inv3), false);
  }
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk22groth16__setup_2einner(r1cs, seed) {
  const rng = _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng3new(seed);
  const m_con = r1cs.constraints.len;
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk20next__power__of__two(m_con < 1 ? 1 : m_con);
  const _n = _bind._0;
  const _log_n = _bind._1;
  const _bind$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr15root__of__unity(_log_n);
  let omega;
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    omega = _ok._0;
  } else {
    return _bind$2;
  }
  let tau = _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng17next__nonzero__fr(rng);
  let z_tau = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3pow(tau, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__u64(BigInt.asUintN(64, BigInt(_n)))), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271);
  while (true) {
    if (_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8is__zero(z_tau)) {
      tau = _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng17next__nonzero__fr(rng);
      z_tau = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3pow(tau, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__u64(BigInt.asUintN(64, BigInt(_n)))), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271);
      continue;
    } else {
      break;
    }
  }
  const alpha = _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng17next__nonzero__fr(rng);
  const beta = _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng17next__nonzero__fr(rng);
  const gamma = _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng17next__nonzero__fr(rng);
  const delta = _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng17next__nonzero__fr(rng);
  const _p$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(gamma);
  let gamma_inv;
  if (_p$2 === undefined) {
    gamma_inv = $panic();
  } else {
    const _p$3 = _p$2;
    gamma_inv = _p$3;
  }
  const _p$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(delta);
  let delta_inv;
  if (_p$3 === undefined) {
    delta_inv = $panic();
  } else {
    const _p$4 = _p$3;
    delta_inv = _p$4;
  }
  const _p$4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__u64(BigInt.asUintN(64, BigInt(_n))));
  let n_inv;
  if (_p$4 === undefined) {
    n_inv = $panic();
  } else {
    const _p$5 = _p$4;
    n_inv = _p$5;
  }
  const lagrange = _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(_n, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero());
  let wk = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271;
  const z_over_n = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(z_tau, n_inv);
  let _tmp$2 = 0;
  while (true) {
    const k = _tmp$2;
    if (k < _n) {
      const _p$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3sub(tau, wk));
      let denom;
      if (_p$5 === undefined) {
        denom = $panic();
      } else {
        const _p$6 = _p$5;
        denom = _p$6;
      }
      const _bind$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(wk, z_over_n), denom);
      if (k < 0 || k >= lagrange.len) {
        $panic();
      }
      lagrange.buf[k] = _bind$3;
      wk = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(wk, omega);
      _tmp$2 = k + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const num_wires = r1cs.num_wires;
  const u_eval = _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(num_wires, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero());
  const v_eval = _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(num_wires, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero());
  const w_eval = _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(num_wires, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero());
  let _tmp$3 = 0;
  while (true) {
    const k = _tmp$3;
    if (k < m_con) {
      if (k < 0 || k >= lagrange.len) {
        $panic();
      }
      const lk = lagrange.buf[k];
      const _bind$3 = r1cs.constraints;
      if (k < 0 || k >= _bind$3.len) {
        $panic();
      }
      const con = _bind$3.buf[k];
      const _bind$4 = con.a.terms;
      const _bind$5 = _bind$4.len;
      const _bind$6 = _bind$4.buf;
      let _tmp$4 = 0;
      while (true) {
        const _ = _tmp$4;
        if (_ < _bind$5) {
          const t = _bind$6[_];
          const _bind$7 = t._0;
          const _bind$8 = t._0;
          if (_bind$8 < 0 || _bind$8 >= u_eval.len) {
            $panic();
          }
          const _bind$9 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(u_eval.buf[_bind$8], _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(t._1, lk));
          if (_bind$7 < 0 || _bind$7 >= u_eval.len) {
            $panic();
          }
          u_eval.buf[_bind$7] = _bind$9;
          _tmp$4 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$7 = con.b.terms;
      const _bind$8 = _bind$7.len;
      const _bind$9 = _bind$7.buf;
      let _tmp$5 = 0;
      while (true) {
        const _ = _tmp$5;
        if (_ < _bind$8) {
          const t = _bind$9[_];
          const _bind$10 = t._0;
          const _bind$11 = t._0;
          if (_bind$11 < 0 || _bind$11 >= v_eval.len) {
            $panic();
          }
          const _bind$12 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(v_eval.buf[_bind$11], _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(t._1, lk));
          if (_bind$10 < 0 || _bind$10 >= v_eval.len) {
            $panic();
          }
          v_eval.buf[_bind$10] = _bind$12;
          _tmp$5 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const _bind$10 = con.c.terms;
      const _bind$11 = _bind$10.len;
      const _bind$12 = _bind$10.buf;
      let _tmp$6 = 0;
      while (true) {
        const _ = _tmp$6;
        if (_ < _bind$11) {
          const t = _bind$12[_];
          const _bind$13 = t._0;
          const _bind$14 = t._0;
          if (_bind$14 < 0 || _bind$14 >= w_eval.len) {
            $panic();
          }
          const _bind$15 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(w_eval.buf[_bind$14], _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(t._1, lk));
          if (_bind$13 < 0 || _bind$13 >= w_eval.len) {
            $panic();
          }
          w_eval.buf[_bind$13] = _bind$15;
          _tmp$6 = _ + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      _tmp$3 = k + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const g1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine9generator();
  const g2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine9generator();
  const alpha_g1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(g1, alpha));
  const beta_g1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(g1, beta));
  const beta_g2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine11scalar__mul(g2, beta));
  const gamma_g2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine11scalar__mul(g2, gamma));
  const delta_g1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(g1, delta));
  const delta_g2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine11scalar__mul(g2, delta));
  const a_query = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE([], 0);
  const b_g1_query = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE([], 0);
  const b_g2_query = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G2AffineE([], 0);
  const ic = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE([], 0);
  const l_query = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE([], 0);
  let _tmp$4 = 0;
  while (true) {
    const j = _tmp$4;
    if (j < num_wires) {
      if (j < 0 || j >= u_eval.len) {
        $panic();
      }
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(a_query, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(g1, u_eval.buf[j])));
      if (j < 0 || j >= v_eval.len) {
        $panic();
      }
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(b_g1_query, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(g1, v_eval.buf[j])));
      if (j < 0 || j >= v_eval.len) {
        $panic();
      }
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(b_g2_query, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine11scalar__mul(g2, v_eval.buf[j])));
      if (j < 0 || j >= u_eval.len) {
        $panic();
      }
      const _tmp$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(beta, u_eval.buf[j]);
      if (j < 0 || j >= v_eval.len) {
        $panic();
      }
      const _tmp$6 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(_tmp$5, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(alpha, v_eval.buf[j]));
      if (j < 0 || j >= w_eval.len) {
        $panic();
      }
      const comb = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(_tmp$6, w_eval.buf[j]);
      if (j <= r1cs.num_public) {
        _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(ic, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(g1, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(comb, gamma_inv))));
      } else {
        _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(l_query, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(g1, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(comb, delta_inv))));
      }
      _tmp$4 = j + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const h_query = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE([], 0);
  let tau_pow = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(z_tau, delta_inv);
  let _tmp$5 = 0;
  while (true) {
    const _i = _tmp$5;
    if (_i < (_n - 1 | 0)) {
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(h_query, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(g1, tau_pow)));
      tau_pow = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(tau_pow, tau);
      _tmp$5 = _i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const vk = new _M0TP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKey(alpha_g1, beta_g2, gamma_g2, delta_g2, ic);
  const pk = new _M0TP215Sam_2dHui_2ddot9moon_2dzk10ProvingKey(vk, beta_g1, delta_g1, a_query, b_g1_query, b_g2_query, l_query, h_query);
  return new _M0DTPC16result6ResultGURP215Sam_2dHui_2ddot9moon_2dzk10ProvingKeyRP215Sam_2dHui_2ddot9moon_2dzk12VerifyingKeyERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok({ _0: pk, _1: vk });
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk14fft__in__place(a, omega) {
  const n = a.len;
  if (n <= 1) {
    return undefined;
  }
  let j = 0;
  let _tmp$2 = 1;
  while (true) {
    const i = _tmp$2;
    if (i < n) {
      let bit = n >> 1;
      while (true) {
        if ((j & bit) !== 0) {
          j = j ^ bit;
          bit = bit >> 1;
          continue;
        } else {
          break;
        }
      }
      j = j ^ bit;
      if (i < j) {
        if (i < 0 || i >= a.len) {
          $panic();
        }
        const tmp = a.buf[i];
        const _bind = j;
        if (_bind < 0 || _bind >= a.len) {
          $panic();
        }
        const _bind$2 = a.buf[_bind];
        if (i < 0 || i >= a.len) {
          $panic();
        }
        a.buf[i] = _bind$2;
        const _bind$3 = j;
        if (_bind$3 < 0 || _bind$3 >= a.len) {
          $panic();
        }
        a.buf[_bind$3] = tmp;
      }
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let len = 2;
  while (true) {
    if (len <= n) {
      const step = n / len | 0;
      const wlen = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3pow(omega, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__u64(BigInt.asUintN(64, BigInt(step))));
      const half = len >> 1;
      let i = 0;
      while (true) {
        if (i < n) {
          let w = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271;
          let _tmp$3 = 0;
          while (true) {
            const k = _tmp$3;
            if (k < half) {
              const _bind = i + k | 0;
              if (_bind < 0 || _bind >= a.len) {
                $panic();
              }
              const u = a.buf[_bind];
              const _bind$2 = (i + k | 0) + half | 0;
              if (_bind$2 < 0 || _bind$2 >= a.len) {
                $panic();
              }
              const v = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(a.buf[_bind$2], w);
              const _bind$3 = i + k | 0;
              const _bind$4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3add(u, v);
              if (_bind$3 < 0 || _bind$3 >= a.len) {
                $panic();
              }
              a.buf[_bind$3] = _bind$4;
              const _bind$5 = (i + k | 0) + half | 0;
              const _bind$6 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3sub(u, v);
              if (_bind$5 < 0 || _bind$5 >= a.len) {
                $panic();
              }
              a.buf[_bind$5] = _bind$6;
              w = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(w, wlen);
              _tmp$3 = k + 1 | 0;
              continue;
            } else {
              break;
            }
          }
          i = i + len | 0;
          continue;
        } else {
          break;
        }
      }
      len = len << 1;
      continue;
    } else {
      return;
    }
  }
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk21coset__fft__in__place(a, omega, shift) {
  let p = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < a.len) {
      if (i < 0 || i >= a.len) {
        $panic();
      }
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(a.buf[i], p);
      if (i < 0 || i >= a.len) {
        $panic();
      }
      a.buf[i] = _bind;
      p = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(p, shift);
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  _M0FP215Sam_2dHui_2ddot9moon_2dzk14fft__in__place(a, omega);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk15ifft__in__place(a, omega) {
  const n = a.len;
  if (n <= 1) {
    return new _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(undefined);
  }
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(omega);
  let omega_inv;
  if (_bind === undefined) {
    return new _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput("root of unity cannot be zero"));
  } else {
    const _Some = _bind;
    omega_inv = _Some;
  }
  const _bind$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__u64(BigInt.asUintN(64, BigInt(n))));
  let n_inv;
  if (_bind$2 === undefined) {
    return new _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput("FFT size cannot be zero"));
  } else {
    const _Some = _bind$2;
    n_inv = _Some;
  }
  _M0FP215Sam_2dHui_2ddot9moon_2dzk14fft__in__place(a, omega_inv);
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < n) {
      if (i < 0 || i >= a.len) {
        $panic();
      }
      const _bind$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(a.buf[i], n_inv);
      if (i < 0 || i >= a.len) {
        $panic();
      }
      a.buf[i] = _bind$3;
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(undefined);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk22coset__ifft__in__place(a, omega, shift) {
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk15ifft__in__place(a, omega);
  if (_bind.$tag === 1) {
    const _ok = _bind;
    _ok._0;
  } else {
    return _bind;
  }
  const _bind$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(shift);
  let shift_inv;
  if (_bind$2 === undefined) {
    return new _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput("coset shift cannot be zero"));
  } else {
    const _Some = _bind$2;
    shift_inv = _Some;
  }
  let p = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271;
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < a.len) {
      if (i < 0 || i >= a.len) {
        $panic();
      }
      const _bind$3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(a.buf[i], p);
      if (i < 0 || i >= a.len) {
        $panic();
      }
      a.buf[i] = _bind$3;
      p = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(p, shift_inv);
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGuRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(undefined);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr25multiplicative__generator() {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__u64(5n);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk15compute__qap__h(r1cs, witness) {
  const m_con = r1cs.constraints.len;
  const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk20next__power__of__two(m_con < 1 ? 1 : m_con);
  const _n = _bind._0;
  const _log_n = _bind._1;
  const _bind$2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr15root__of__unity(_log_n);
  let omega;
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    omega = _ok._0;
  } else {
    return _bind$2;
  }
  const shift = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr25multiplicative__generator();
  const a_poly = _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(_n, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero());
  const b_poly = _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(_n, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero());
  const c_poly = _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(_n, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero());
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < m_con) {
      const _bind$3 = r1cs.constraints;
      if (i < 0 || i >= _bind$3.len) {
        $panic();
      }
      const con = _bind$3.buf[i];
      const _bind$4 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4eval(con.a, witness);
      if (i < 0 || i >= a_poly.len) {
        $panic();
      }
      a_poly.buf[i] = _bind$4;
      const _bind$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4eval(con.b, witness);
      if (i < 0 || i >= b_poly.len) {
        $panic();
      }
      b_poly.buf[i] = _bind$5;
      const _bind$6 = _M0MP215Sam_2dHui_2ddot9moon_2dzk17LinearCombination4eval(con.c, witness);
      if (i < 0 || i >= c_poly.len) {
        $panic();
      }
      c_poly.buf[i] = _bind$6;
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk15ifft__in__place(a_poly, omega);
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    _ok._0;
  } else {
    return _bind$3;
  }
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk15ifft__in__place(b_poly, omega);
  if (_bind$4.$tag === 1) {
    const _ok = _bind$4;
    _ok._0;
  } else {
    return _bind$4;
  }
  const _bind$5 = _M0FP215Sam_2dHui_2ddot9moon_2dzk15ifft__in__place(c_poly, omega);
  if (_bind$5.$tag === 1) {
    const _ok = _bind$5;
    _ok._0;
  } else {
    return _bind$5;
  }
  _M0FP215Sam_2dHui_2ddot9moon_2dzk21coset__fft__in__place(a_poly, omega, shift);
  _M0FP215Sam_2dHui_2ddot9moon_2dzk21coset__fft__in__place(b_poly, omega, shift);
  _M0FP215Sam_2dHui_2ddot9moon_2dzk21coset__fft__in__place(c_poly, omega, shift);
  const z_coset = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3pow(shift, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2569from__u64(BigInt.asUintN(64, BigInt(_n)))), _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3oneN6recordS3271);
  const _bind$6 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3inv(z_coset);
  let z_inv;
  if (_bind$6 === undefined) {
    return new _M0DTPC16result6ResultGRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidR1cs("coset vanishing polynomial is zero"));
  } else {
    const _Some = _bind$6;
    z_inv = _Some;
  }
  let _tmp$3 = 0;
  while (true) {
    const i = _tmp$3;
    if (i < _n) {
      if (i < 0 || i >= a_poly.len) {
        $panic();
      }
      const _tmp$4 = a_poly.buf[i];
      if (i < 0 || i >= b_poly.len) {
        $panic();
      }
      const _tmp$5 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(_tmp$4, b_poly.buf[i]);
      if (i < 0 || i >= c_poly.len) {
        $panic();
      }
      const _bind$7 = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3sub(_tmp$5, c_poly.buf[i]), z_inv);
      if (i < 0 || i >= a_poly.len) {
        $panic();
      }
      a_poly.buf[i] = _bind$7;
      _tmp$3 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$7 = _M0FP215Sam_2dHui_2ddot9moon_2dzk22coset__ifft__in__place(a_poly, omega, shift);
  if (_bind$7.$tag === 1) {
    const _ok = _bind$7;
    _ok._0;
  } else {
    return _bind$7;
  }
  if (_n <= 1) {
    return new _M0DTPC16result6ResultGRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrE([], 0));
  }
  const h = _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(_n - 1 | 0, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr4zero());
  let _tmp$4 = 0;
  while (true) {
    const i = _tmp$4;
    if (i < (_n - 1 | 0)) {
      if (i < 0 || i >= a_poly.len) {
        $panic();
      }
      const _bind$8 = a_poly.buf[i];
      if (i < 0 || i >= h.len) {
        $panic();
      }
      h.buf[i] = _bind$8;
      _tmp$4 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGRPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(h);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk7g1__msm(bases, scalars) {
  if (bases.len !== scalars.len) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "g1_msm length mismatch: ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, bases.len);
    const _p$3 = " bases vs ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, scalars.len);
    const _p$4 = " scalars";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G1ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput(_string_builder.val));
  }
  const n = bases.len;
  if (n === 0) {
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G1ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity());
  }
  if (n < 8) {
    let acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity();
    let _tmp$2 = 0;
    while (true) {
      const i = _tmp$2;
      if (i < n) {
        let _tmp$3;
        if (i < 0 || i >= bases.len) {
          $panic();
        }
        if (!bases.buf[i].infinity) {
          if (i < 0 || i >= scalars.len) {
            $panic();
          }
          _tmp$3 = !_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8is__zero(scalars.buf[i]);
        } else {
          _tmp$3 = false;
        }
        if (_tmp$3) {
          const _tmp$4 = acc;
          if (i < 0 || i >= bases.len) {
            $panic();
          }
          const _tmp$5 = bases.buf[i];
          if (i < 0 || i >= scalars.len) {
            $panic();
          }
          acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(_tmp$4, _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(_tmp$5, scalars.buf[i]));
        }
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G1ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(acc);
  }
  const c = n < 32 ? 4 : n < 256 ? 6 : n < 2048 ? 8 : 10;
  const num_buckets = (1 << c) - 1 | 0;
  const _p$2 = (1 << c) - 1 | 0;
  const mask = BigInt.asUintN(64, BigInt(_p$2));
  const num_windows = ((254 + c | 0) - 1 | 0) / c | 0;
  const raw_scalars = _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(n, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2564zeroN6recordS2573);
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < n) {
      if (i < 0 || i >= scalars.len) {
        $panic();
      }
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8to__u256(scalars.buf[i]);
      if (i < 0 || i >= raw_scalars.len) {
        $panic();
      }
      raw_scalars.buf[i] = _bind;
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let total = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity();
  let _tmp$3 = num_windows - 1 | 0;
  while (true) {
    const w = _tmp$3;
    if (w >= 0) {
      let _tmp$4 = 0;
      while (true) {
        const _k = _tmp$4;
        if (_k < c) {
          total = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective6double(total);
          _tmp$4 = _k + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const buckets = $make_array_len_and_init(num_buckets, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity());
      const bit_offset = Math.imul(w, c) | 0;
      let _tmp$5 = 0;
      while (true) {
        const i = _tmp$5;
        if (i < n) {
          _L: {
            if (i < 0 || i >= bases.len) {
              $panic();
            }
            if (bases.buf[i].infinity) {
              break _L;
            }
            if (i < 0 || i >= raw_scalars.len) {
              $panic();
            }
            const sc = raw_scalars.buf[i];
            if (BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, sc.l0 | sc.l1) | sc.l2) | sc.l3)) === BigInt.asUintN(64, 0n)) {
              break _L;
            }
            const limb_idx = bit_offset / 64 | 0;
            const intra = bit_offset % 64 | 0;
            let lo_limb;
            switch (limb_idx) {
              case 0: {
                lo_limb = sc.l0;
                break;
              }
              case 1: {
                lo_limb = sc.l1;
                break;
              }
              case 2: {
                lo_limb = sc.l2;
                break;
              }
              default: {
                lo_limb = sc.l3;
              }
            }
            let bits = BigInt.asUintN(64, BigInt.asUintN(64, lo_limb) >> BigInt(intra & 63));
            if ((intra + c | 0) > 64 && limb_idx < 3) {
              const _bind = limb_idx + 1 | 0;
              let hi_limb;
              switch (_bind) {
                case 1: {
                  hi_limb = sc.l1;
                  break;
                }
                case 2: {
                  hi_limb = sc.l2;
                  break;
                }
                default: {
                  hi_limb = sc.l3;
                }
              }
              bits = BigInt.asUintN(64, bits | BigInt.asUintN(64, hi_limb << BigInt(64 - intra & 63)));
            }
            const bucket_idx = Number(BigInt.asIntN(32, BigInt.asUintN(64, bits & mask))) | 0;
            if (bucket_idx !== 0) {
              const _tmp$6 = bucket_idx - 1 | 0;
              const _tmp$7 = bucket_idx - 1 | 0;
              const _tmp$8 = _tmp$7 >>> 0 < buckets.length ? buckets[_tmp$7] : $oob();
              if (i < 0 || i >= bases.len) {
                $panic();
              }
              if (_tmp$6 >>> 0 < buckets.length) {
                buckets[_tmp$6] = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10add__mixed(_tmp$8, bases.buf[i]);
              } else {
                $oob();
              }
            }
            break _L;
          }
          _tmp$5 = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      let running = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity();
      let window_sum = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective8identity();
      let _tmp$6 = num_buckets - 1 | 0;
      while (true) {
        const b = _tmp$6;
        if (b >= 0) {
          if (!_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective12is__identity(b >>> 0 < buckets.length ? buckets[b] : $oob())) {
            running = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(running, b >>> 0 < buckets.length ? buckets[b] : $oob());
          }
          if (!_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective12is__identity(running)) {
            window_sum = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(window_sum, running);
          }
          _tmp$6 = b - 1 | 0;
          continue;
        } else {
          break;
        }
      }
      total = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(total, window_sum);
      _tmp$3 = w - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G1ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(total);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective10add__mixed(self, other) {
  if (other.infinity) {
    return self;
  }
  if (_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective12is__identity(self)) {
    return _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine14to__projective(other);
  }
  const z1z1 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(self.z);
  const u2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(other.x, z1z1);
  const s2 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(other.y, self.z), z1z1);
  if (_M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq2PB2Eq5equal(self.x, u2)) {
    if (_M0IP215Sam_2dHui_2ddot9moon_2dzk3Fq2PB2Eq5equal(self.y, s2)) {
      return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective6double(self);
    } else {
      return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity();
    }
  }
  const h = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(u2, self.x);
  const hh = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(h);
  const i = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(hh));
  const j = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(h, i);
  const r = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(s2, self.y));
  const v = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.x, i);
  const x3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(r), j), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(v));
  const y3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(r, _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(v, x3)), _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26double(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23mul(self.y, j)));
  const z3 = _M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq26square(_M0MP215Sam_2dHui_2ddot9moon_2dzk3Fq23add(self.z, h)), z1z1), hh);
  return new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G2Projective(x3, y3, z3);
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk7g2__msm(bases, scalars) {
  if (bases.len !== scalars.len) {
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "g2_msm length mismatch: ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, bases.len);
    const _p$3 = " bases vs ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGiE(_string_builder, scalars.len);
    const _p$4 = " scalars";
    _string_builder.val = `${_string_builder.val}${_p$4}`;
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G2ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput(_string_builder.val));
  }
  const n = bases.len;
  if (n === 0) {
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G2ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity());
  }
  if (n < 8) {
    let acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity();
    let _tmp$2 = 0;
    while (true) {
      const i = _tmp$2;
      if (i < n) {
        let _tmp$3;
        if (i < 0 || i >= bases.len) {
          $panic();
        }
        if (!bases.buf[i].infinity) {
          if (i < 0 || i >= scalars.len) {
            $panic();
          }
          _tmp$3 = !_M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8is__zero(scalars.buf[i]);
        } else {
          _tmp$3 = false;
        }
        if (_tmp$3) {
          const _tmp$4 = acc;
          if (i < 0 || i >= bases.len) {
            $panic();
          }
          const _tmp$5 = bases.buf[i];
          if (i < 0 || i >= scalars.len) {
            $panic();
          }
          acc = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective3add(_tmp$4, _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine11scalar__mul(_tmp$5, scalars.buf[i]));
        }
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G2ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(acc);
  }
  const c = n < 32 ? 4 : n < 256 ? 6 : 8;
  const num_buckets = (1 << c) - 1 | 0;
  const _p$2 = (1 << c) - 1 | 0;
  const mask = BigInt.asUintN(64, BigInt(_p$2));
  const num_windows = ((254 + c | 0) - 1 | 0) / c | 0;
  const raw_scalars = _M0MPC15array5Array4makeGRP215Sam_2dHui_2ddot9moon_2dzk4U256E(n, _M0MP215Sam_2dHui_2ddot9moon_2dzk4U2564zeroN6recordS2573);
  let _tmp$2 = 0;
  while (true) {
    const i = _tmp$2;
    if (i < n) {
      if (i < 0 || i >= scalars.len) {
        $panic();
      }
      const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr8to__u256(scalars.buf[i]);
      if (i < 0 || i >= raw_scalars.len) {
        $panic();
      }
      raw_scalars.buf[i] = _bind;
      _tmp$2 = i + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  let total = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity();
  let _tmp$3 = num_windows - 1 | 0;
  while (true) {
    const w = _tmp$3;
    if (w >= 0) {
      let _tmp$4 = 0;
      while (true) {
        const _k = _tmp$4;
        if (_k < c) {
          total = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective6double(total);
          _tmp$4 = _k + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      const buckets = $make_array_len_and_init(num_buckets, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity());
      const bit_offset = Math.imul(w, c) | 0;
      let _tmp$5 = 0;
      while (true) {
        const i = _tmp$5;
        if (i < n) {
          _L: {
            if (i < 0 || i >= bases.len) {
              $panic();
            }
            if (bases.buf[i].infinity) {
              break _L;
            }
            if (i < 0 || i >= raw_scalars.len) {
              $panic();
            }
            const sc = raw_scalars.buf[i];
            if (BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, BigInt.asUintN(64, sc.l0 | sc.l1) | sc.l2) | sc.l3)) === BigInt.asUintN(64, 0n)) {
              break _L;
            }
            const limb_idx = bit_offset / 64 | 0;
            const intra = bit_offset % 64 | 0;
            let lo_limb;
            switch (limb_idx) {
              case 0: {
                lo_limb = sc.l0;
                break;
              }
              case 1: {
                lo_limb = sc.l1;
                break;
              }
              case 2: {
                lo_limb = sc.l2;
                break;
              }
              default: {
                lo_limb = sc.l3;
              }
            }
            let bits = BigInt.asUintN(64, BigInt.asUintN(64, lo_limb) >> BigInt(intra & 63));
            if ((intra + c | 0) > 64 && limb_idx < 3) {
              const _bind = limb_idx + 1 | 0;
              let hi_limb;
              switch (_bind) {
                case 1: {
                  hi_limb = sc.l1;
                  break;
                }
                case 2: {
                  hi_limb = sc.l2;
                  break;
                }
                default: {
                  hi_limb = sc.l3;
                }
              }
              bits = BigInt.asUintN(64, bits | BigInt.asUintN(64, hi_limb << BigInt(64 - intra & 63)));
            }
            const bucket_idx = Number(BigInt.asIntN(32, BigInt.asUintN(64, bits & mask))) | 0;
            if (bucket_idx !== 0) {
              const _tmp$6 = bucket_idx - 1 | 0;
              const _tmp$7 = bucket_idx - 1 | 0;
              const _tmp$8 = _tmp$7 >>> 0 < buckets.length ? buckets[_tmp$7] : $oob();
              if (i < 0 || i >= bases.len) {
                $panic();
              }
              if (_tmp$6 >>> 0 < buckets.length) {
                buckets[_tmp$6] = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective10add__mixed(_tmp$8, bases.buf[i]);
              } else {
                $oob();
              }
            }
            break _L;
          }
          _tmp$5 = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      let running = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity();
      let window_sum = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective8identity();
      let _tmp$6 = num_buckets - 1 | 0;
      while (true) {
        const b = _tmp$6;
        if (b >= 0) {
          if (!_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective12is__identity(b >>> 0 < buckets.length ? buckets[b] : $oob())) {
            running = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective3add(running, b >>> 0 < buckets.length ? buckets[b] : $oob());
          }
          if (!_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective12is__identity(running)) {
            window_sum = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective3add(window_sum, running);
          }
          _tmp$6 = b - 1 | 0;
          continue;
        } else {
          break;
        }
      }
      total = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective3add(total, window_sum);
      _tmp$3 = w - 1 | 0;
      continue;
    } else {
      break;
    }
  }
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk12G2ProjectiveRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(total);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3neg(self) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective12is__identity(self) ? self : new _M0TP215Sam_2dHui_2ddot9moon_2dzk12G1Projective(self.x, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp3neg(self.y), self.z);
}
function _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3sub(self, other) {
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(self, _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3neg(other));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk22groth16__prove_2einner(pk, r1cs, witness, r, s, blinding_seed) {
  const _bind = _M0MP215Sam_2dHui_2ddot9moon_2dzk4R1cs14check__witness(r1cs, witness);
  if (_bind.$tag === 1) {
    const _ok = _bind;
    _ok._0;
  } else {
    return _bind;
  }
  const rng = _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng3new(blinding_seed);
  let blind_r;
  if (r === undefined) {
    blind_r = _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng17next__nonzero__fr(rng);
  } else {
    const _Some = r;
    blind_r = _Some;
  }
  let blind_s;
  if (s === undefined) {
    blind_s = _M0MP215Sam_2dHui_2ddot9moon_2dzk7SeedRng17next__nonzero__fr(rng);
  } else {
    const _Some = s;
    blind_s = _Some;
  }
  const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk15compute__qap__h(r1cs, witness);
  let h_coeffs;
  if (_bind$2.$tag === 1) {
    const _ok = _bind$2;
    h_coeffs = _ok._0;
  } else {
    return _bind$2;
  }
  const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk7g1__msm(pk.a_query, witness);
  let a_msm;
  if (_bind$3.$tag === 1) {
    const _ok = _bind$3;
    a_msm = _ok._0;
  } else {
    return _bind$3;
  }
  const a_proj = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine14to__projective(pk.vk.alpha_g1), a_msm), _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(pk.delta_g1, blind_r));
  const a_aff = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(a_proj);
  const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk7g2__msm(pk.b_g2_query, witness);
  let b2_msm;
  if (_bind$4.$tag === 1) {
    const _ok = _bind$4;
    b2_msm = _ok._0;
  } else {
    return _bind$4;
  }
  const b2_proj = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine14to__projective(pk.vk.beta_g2), b2_msm), _M0MP215Sam_2dHui_2ddot9moon_2dzk8G2Affine11scalar__mul(pk.vk.delta_g2, blind_s));
  const b_aff = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G2Projective10to__affine(b2_proj);
  const _bind$5 = _M0FP215Sam_2dHui_2ddot9moon_2dzk7g1__msm(pk.b_g1_query, witness);
  let b1_msm;
  if (_bind$5.$tag === 1) {
    const _ok = _bind$5;
    b1_msm = _ok._0;
  } else {
    return _bind$5;
  }
  const b1_proj = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine14to__projective(pk.beta_g1), b1_msm), _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(pk.delta_g1, blind_s));
  const priv_witness = new _M0TPB5ArrayGRP215Sam_2dHui_2ddot9moon_2dzk2FrE([], 0);
  let _tmp$2 = r1cs.num_public + 1 | 0;
  while (true) {
    const j = _tmp$2;
    if (j < witness.len) {
      if (j < 0 || j >= witness.len) {
        $panic();
      }
      _M0MPC15array5Array4pushGRP215Sam_2dHui_2ddot9moon_2dzk8G1AffineE(priv_witness, witness.buf[j]);
      _tmp$2 = j + 1 | 0;
      continue;
    } else {
      break;
    }
  }
  const _bind$6 = _M0FP215Sam_2dHui_2ddot9moon_2dzk7g1__msm(pk.l_query, priv_witness);
  let l_msm;
  if (_bind$6.$tag === 1) {
    const _ok = _bind$6;
    l_msm = _ok._0;
  } else {
    return _bind$6;
  }
  const _bind$7 = _M0FP215Sam_2dHui_2ddot9moon_2dzk7g1__msm(pk.h_query, h_coeffs);
  let h_msm;
  if (_bind$7.$tag === 1) {
    const _ok = _bind$7;
    h_msm = _ok._0;
  } else {
    return _bind$7;
  }
  const c_proj = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3sub(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(_M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective3add(l_msm, h_msm), _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective11scalar__mul(a_proj, blind_s)), _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective11scalar__mul(b1_proj, blind_r)), _M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine11scalar__mul(pk.delta_g1, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr3mul(blind_r, blind_s)));
  const c_aff = _M0MP215Sam_2dHui_2ddot9moon_2dzk12G1Projective10to__affine(c_proj);
  return new _M0DTPC16result6ResultGRP215Sam_2dHui_2ddot9moon_2dzk5ProofRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(new _M0TP215Sam_2dHui_2ddot9moon_2dzk5Proof(a_aff, b_aff, c_aff));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk14groth16__prove(pk, r1cs, witness, r$46$opt, s$46$opt, blinding_seed$46$opt) {
  let r;
  if (r$46$opt.$tag === 1) {
    const _Some = r$46$opt;
    r = _Some._0;
  } else {
    r = undefined;
  }
  let s;
  if (s$46$opt.$tag === 1) {
    const _Some = s$46$opt;
    s = _Some._0;
  } else {
    s = undefined;
  }
  let blinding_seed;
  if (blinding_seed$46$opt === undefined) {
    blinding_seed = 6506382401114949121n;
  } else {
    const _Some = blinding_seed$46$opt;
    blinding_seed = _Some;
  }
  return _M0FP215Sam_2dHui_2ddot9moon_2dzk22groth16__prove_2einner(pk, r1cs, witness, r, s, blinding_seed);
}
function _M0IP215Sam_2dHui_2ddot9moon_2dzk2FrPB4Show6output(self, logger) {
  logger.method_table.method_0(logger.self, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr11to__decimal(self));
}
function _M0IP215Sam_2dHui_2ddot9moon_2dzk2FpPB4Show6output(self, logger) {
  logger.method_table.method_0(logger.self, _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fp11to__decimal(self));
}
function _M0FP215Sam_2dHui_2ddot9moon_2dzk14error__message(err) {
  switch (err.$tag) {
    case 14: {
      const _InvalidFieldElement = err;
      const _m = _InvalidFieldElement._0;
      const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$2 = "InvalidFieldElement: ";
      _string_builder.val = `${_string_builder.val}${_p$2}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder, _m);
      return _string_builder.val;
    }
    case 13: {
      const _InvalidCurvePoint = err;
      const _m$2 = _InvalidCurvePoint._0;
      const _string_builder$2 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$3 = "InvalidCurvePoint: ";
      _string_builder$2.val = `${_string_builder$2.val}${_p$3}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$2, _m$2);
      return _string_builder$2.val;
    }
    case 12: {
      const _InvalidSubgroup = err;
      const _m$3 = _InvalidSubgroup._0;
      const _string_builder$3 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$4 = "InvalidSubgroup: ";
      _string_builder$3.val = `${_string_builder$3.val}${_p$4}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$3, _m$3);
      return _string_builder$3.val;
    }
    case 11: {
      const _InvalidR1cs = err;
      const _m$4 = _InvalidR1cs._0;
      const _string_builder$4 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$5 = "InvalidR1cs: ";
      _string_builder$4.val = `${_string_builder$4.val}${_p$5}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$4, _m$4);
      return _string_builder$4.val;
    }
    case 10: {
      const _UnsatisfiedConstraint = err;
      const _m$5 = _UnsatisfiedConstraint._0;
      const _string_builder$5 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$6 = "UnsatisfiedConstraint: ";
      _string_builder$5.val = `${_string_builder$5.val}${_p$6}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$5, _m$5);
      return _string_builder$5.val;
    }
    case 9: {
      const _InvalidProof = err;
      const _m$6 = _InvalidProof._0;
      const _string_builder$6 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$7 = "InvalidProof: ";
      _string_builder$6.val = `${_string_builder$6.val}${_p$7}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$6, _m$6);
      return _string_builder$6.val;
    }
    case 8: {
      const _InvalidJson = err;
      const _m$7 = _InvalidJson._0;
      const _string_builder$7 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$8 = "InvalidJson: ";
      _string_builder$7.val = `${_string_builder$7.val}${_p$8}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$7, _m$7);
      return _string_builder$7.val;
    }
    case 7: {
      const _InvalidInput = err;
      const _m$8 = _InvalidInput._0;
      const _string_builder$8 = _M0MPB13StringBuilder21StringBuilder_2einner(8);
      const _p$9 = "InvalidInput: ";
      _string_builder$8.val = `${_string_builder$8.val}${_p$9}`;
      _M0MPB13StringBuilder13write__objectGsE(_string_builder$8, _m$8);
      return _string_builder$8.val;
    }
    default: {
      return _M0FP15Error10to__string(err);
    }
  }
}
function _M0FP315Sam_2dHui_2ddot9moon_2dzk3web9json__err(err) {
  const _tmp$2 = { _0: "ok", _1: _M0DTPC14json4Json5False__ };
  const _p$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14error__message(err);
  const _bind = [_tmp$2, { _0: "error", _1: new _M0DTPC14json4Json6String(_p$2) }];
  const obj = _M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind, 0, 2), undefined);
  return _M0MPC14json4Json17stringify_2einner(new _M0DTPC14json4Json6Object(obj), false, 0, undefined);
}
function _M0FP315Sam_2dHui_2ddot9moon_2dzk3web18parse__params__map(raw) {
  const _bind = [];
  const m = _M0MPB3Map3MapGssE(new _M0TPB9ArrayViewGUssEE(_bind, 0, 0), undefined);
  const _bind$2 = _M0MPC16string6String4trim(raw, undefined);
  if ((_bind$2.end - _bind$2.start | 0) === 0) {
    return new _M0DTPC16result6ResultGRPB3MapGssERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(m);
  }
  let parsed;
  let _try_err;
  _L: {
    _L$2: {
      const _bind$3 = _M0FPC14json13parse_2einner(new _M0TPC16string10StringView(raw, 0, raw.length), 128, false, false);
      if (_bind$3.$tag === 1) {
        const _ok = _bind$3;
        parsed = _ok._0;
      } else {
        const _err = _bind$3;
        _try_err = _err._0;
        break _L$2;
      }
      break _L;
    }
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "invalid params JSON: ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGRPC14json10ParseErrorE(_string_builder, _try_err);
    return new _M0DTPC16result6ResultGRPB3MapGssERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson(_string_builder.val));
  }
  if (parsed.$tag === 6) {
    const _Object = parsed;
    const _obj = _Object._0;
    let _tmp$2 = _obj.head;
    while (true) {
      const _p$2 = _tmp$2;
      if (_p$2 === undefined) {
        break;
      } else {
        const _p$3 = _p$2;
        const _p$4 = _p$3;
        const _p$5 = _p$4.key;
        const _p$6 = _p$4.value;
        const _p$7 = _p$4.next;
        switch (_p$6.$tag) {
          case 4: {
            const _p$8 = _p$6;
            const _p$9 = _p$8._0;
            _M0MPB3Map3setGssE(m, _p$5, _p$9);
            break;
          }
          case 3: {
            const _p$10 = _p$6;
            const _p$11 = _p$10._0;
            _M0MPB3Map3setGssE(m, _p$5, _M0MPC15int645Int6418to__string_2einner($i64_trunc_f64(_p$11), 10));
            break;
          }
          case 1: {
            _M0MPB3Map3setGssE(m, _p$5, "1");
            break;
          }
          case 2: {
            _M0MPB3Map3setGssE(m, _p$5, "0");
            break;
          }
        }
        _tmp$2 = _p$7;
        continue;
      }
    }
  } else {
    return new _M0DTPC16result6ResultGRPB3MapGssERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error51Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidJson("params must be a JSON object"));
  }
  return new _M0DTPC16result6ResultGRPB3MapGssERP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(m);
}
function _M0FP315Sam_2dHui_2ddot9moon_2dzk3web14get__fr__param(params, key, def) {
  const _bind = _M0MPB3Map3getGssE(params, key);
  let raw;
  if (_bind === undefined) {
    raw = def;
  } else {
    const _Some = _bind;
    raw = _Some;
  }
  return _M0MP215Sam_2dHui_2ddot9moon_2dzk2Fr9from__str(raw);
}
function _M0FP315Sam_2dHui_2ddot9moon_2dzk3web15get__int__param(params, key, def) {
  const _bind = _M0MPB3Map3getGssE(params, key);
  if (_bind === undefined) {
    return new _M0DTPC16result6ResultGiRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(def);
  } else {
    const _Some = _bind;
    const _v = _Some;
    let _try_err;
    _L: {
      const _bind$2 = _M0FPC28internal7strconv18parse__int_2einner(new _M0TPC16string10StringView(_v, 0, _v.length), 0);
      let _tmp$2;
      if (_bind$2.$tag === 1) {
        const _ok = _bind$2;
        _tmp$2 = _ok._0;
      } else {
        const _err = _bind$2;
        _try_err = _err._0;
        break _L;
      }
      return new _M0DTPC16result6ResultGiRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE2Ok(_tmp$2);
    }
    const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
    const _p$2 = "invalid int for ";
    _string_builder.val = `${_string_builder.val}${_p$2}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, key);
    const _p$3 = ": ";
    _string_builder.val = `${_string_builder.val}${_p$3}`;
    _M0MPB13StringBuilder13write__objectGsE(_string_builder, _v);
    return new _M0DTPC16result6ResultGiRP215Sam_2dHui_2ddot9moon_2dzk7ZkErrorE3Err(new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput(_string_builder.val));
  }
}
function _M0FP315Sam_2dHui_2ddot9moon_2dzk3web20prove__circuit__json(circuit, params_json, tamper_pi_a) {
  let _try_err;
  _L: {
    const _bind = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web18parse__params__map(params_json);
    let params;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      params = _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
    let _bind$2;
    switch (circuit) {
      case "cubic": {
        const _bind$3 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web14get__fr__param(params, "x", "3");
        let _tmp$2;
        if (_bind$3.$tag === 1) {
          const _ok = _bind$3;
          _tmp$2 = _ok._0;
        } else {
          const _err = _bind$3;
          _try_err = _err._0;
          break _L;
        }
        const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14circuit__cubic(_tmp$2);
        if (_bind$4.$tag === 1) {
          const _ok = _bind$4;
          _bind$2 = _ok._0;
        } else {
          const _err = _bind$4;
          _try_err = _err._0;
          break _L;
        }
        break;
      }
      case "factor": {
        const _bind$5 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web14get__fr__param(params, "a", "17");
        let _tmp$3;
        if (_bind$5.$tag === 1) {
          const _ok = _bind$5;
          _tmp$3 = _ok._0;
        } else {
          const _err = _bind$5;
          _try_err = _err._0;
          break _L;
        }
        const _tmp$4 = _tmp$3;
        const _bind$6 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web14get__fr__param(params, "b", "23");
        let _tmp$5;
        if (_bind$6.$tag === 1) {
          const _ok = _bind$6;
          _tmp$5 = _ok._0;
        } else {
          const _err = _bind$6;
          _try_err = _err._0;
          break _L;
        }
        const _bind$7 = _M0FP215Sam_2dHui_2ddot9moon_2dzk15circuit__factor(_tmp$4, _tmp$5);
        if (_bind$7.$tag === 1) {
          const _ok = _bind$7;
          _bind$2 = _ok._0;
        } else {
          const _err = _bind$7;
          _try_err = _err._0;
          break _L;
        }
        break;
      }
      case "mimc7": {
        const _bind$8 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web14get__fr__param(params, "preimage", "12345");
        let _tmp$6;
        if (_bind$8.$tag === 1) {
          const _ok = _bind$8;
          _tmp$6 = _ok._0;
        } else {
          const _err = _bind$8;
          _try_err = _err._0;
          break _L;
        }
        const _tmp$7 = _tmp$6;
        const _bind$9 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web14get__fr__param(params, "key", "67890");
        let _tmp$8;
        if (_bind$9.$tag === 1) {
          const _ok = _bind$9;
          _tmp$8 = _ok._0;
        } else {
          const _err = _bind$9;
          _try_err = _err._0;
          break _L;
        }
        const _bind$10 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14circuit__mimc7(_tmp$7, _tmp$8);
        if (_bind$10.$tag === 1) {
          const _ok = _bind$10;
          _bind$2 = _ok._0;
        } else {
          const _err = _bind$10;
          _try_err = _err._0;
          break _L;
        }
        break;
      }
      case "merkle_mimc": {
        const _bind$11 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web14get__fr__param(params, "leaf", "111");
        let _tmp$9;
        if (_bind$11.$tag === 1) {
          const _ok = _bind$11;
          _tmp$9 = _ok._0;
        } else {
          const _err = _bind$11;
          _try_err = _err._0;
          break _L;
        }
        const _tmp$10 = _tmp$9;
        const _bind$12 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web14get__fr__param(params, "sibling0", "222");
        let _tmp$11;
        if (_bind$12.$tag === 1) {
          const _ok = _bind$12;
          _tmp$11 = _ok._0;
        } else {
          const _err = _bind$12;
          _try_err = _err._0;
          break _L;
        }
        const _tmp$12 = _tmp$11;
        const _bind$13 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web15get__int__param(params, "dir0", 1);
        let _tmp$13;
        if (_bind$13.$tag === 1) {
          const _ok = _bind$13;
          _tmp$13 = _ok._0;
        } else {
          const _err = _bind$13;
          _try_err = _err._0;
          break _L;
        }
        const _tmp$14 = _tmp$13 !== 0;
        const _bind$14 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web14get__fr__param(params, "sibling1", "333");
        let _tmp$15;
        if (_bind$14.$tag === 1) {
          const _ok = _bind$14;
          _tmp$15 = _ok._0;
        } else {
          const _err = _bind$14;
          _try_err = _err._0;
          break _L;
        }
        const _tmp$16 = _tmp$15;
        const _bind$15 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web15get__int__param(params, "dir1", 0);
        let _tmp$17;
        if (_bind$15.$tag === 1) {
          const _ok = _bind$15;
          _tmp$17 = _ok._0;
        } else {
          const _err = _bind$15;
          _try_err = _err._0;
          break _L;
        }
        const _bind$16 = _M0FP215Sam_2dHui_2ddot9moon_2dzk21circuit__merkle__mimc(_tmp$10, _tmp$12, _tmp$14, _tmp$16, _tmp$17 !== 0);
        if (_bind$16.$tag === 1) {
          const _ok = _bind$16;
          _bind$2 = _ok._0;
        } else {
          const _err = _bind$16;
          _try_err = _err._0;
          break _L;
        }
        break;
      }
      case "range8": {
        const _bind$17 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web15get__int__param(params, "value", 173);
        let _tmp$18;
        if (_bind$17.$tag === 1) {
          const _ok = _bind$17;
          _tmp$18 = _ok._0;
        } else {
          const _err = _bind$17;
          _try_err = _err._0;
          break _L;
        }
        const _tmp$19 = _tmp$18;
        const _bind$18 = _M0FP315Sam_2dHui_2ddot9moon_2dzk3web14get__fr__param(params, "salt", "9999");
        let _tmp$20;
        if (_bind$18.$tag === 1) {
          const _ok = _bind$18;
          _tmp$20 = _ok._0;
        } else {
          const _err = _bind$18;
          _try_err = _err._0;
          break _L;
        }
        const _bind$19 = _M0FP215Sam_2dHui_2ddot9moon_2dzk15circuit__range8(_tmp$19, _tmp$20);
        if (_bind$19.$tag === 1) {
          const _ok = _bind$19;
          _bind$2 = _ok._0;
        } else {
          const _err = _bind$19;
          _try_err = _err._0;
          break _L;
        }
        break;
      }
      default: {
        const _string_builder = _M0MPB13StringBuilder21StringBuilder_2einner(8);
        const _p$2 = "unknown circuit: ";
        _string_builder.val = `${_string_builder.val}${_p$2}`;
        _M0MPB13StringBuilder13write__objectGsE(_string_builder, circuit);
        _try_err = new _M0DTPC15error5Error52Sam_2dHui_2ddot_2fmoon_2dzk_2eZkError_2eInvalidInput(_string_builder.val);
        break _L;
      }
    }
    const _r1cs = _bind$2._0;
    const _witness = _bind$2._1;
    const _bind$20 = _M0FP215Sam_2dHui_2ddot9moon_2dzk22groth16__setup_2einner(_r1cs, 2316557917530095617n);
    let _bind$21;
    if (_bind$20.$tag === 1) {
      const _ok = _bind$20;
      _bind$21 = _ok._0;
    } else {
      const _err = _bind$20;
      _try_err = _err._0;
      break _L;
    }
    const _pk = _bind$21._0;
    const _vk = _bind$21._1;
    const _bind$22 = _M0FP215Sam_2dHui_2ddot9moon_2dzk14groth16__prove(_pk, _r1cs, _witness, _M0DTPC16option6OptionGORP215Sam_2dHui_2ddot9moon_2dzk2FrE4None__, _M0DTPC16option6OptionGORP215Sam_2dHui_2ddot9moon_2dzk2FrE4None__, _M0FP315Sam_2dHui_2ddot9moon_2dzk3web20prove__circuit__jsonN6constrS3927);
    let raw_proof;
    if (_bind$22.$tag === 1) {
      const _ok = _bind$22;
      raw_proof = _ok._0;
    } else {
      const _err = _bind$22;
      _try_err = _err._0;
      break _L;
    }
    const proof = tamper_pi_a !== 0 ? _M0MP215Sam_2dHui_2ddot9moon_2dzk5Proof3new(_M0MP215Sam_2dHui_2ddot9moon_2dzk8G1Affine3neg(raw_proof.a), raw_proof.b, raw_proof.c) : raw_proof;
    const pub_in = _M0MP215Sam_2dHui_2ddot9moon_2dzk4R1cs14public__inputs(_r1cs, _witness);
    const _bind$23 = _M0FP215Sam_2dHui_2ddot9moon_2dzk15groth16__verify(_vk, pub_in, proof);
    let verified;
    if (_bind$23.$tag === 1) {
      const _ok = _bind$23;
      verified = _ok._0;
    } else {
      const _err = _bind$23;
      _try_err = _err._0;
      break _L;
    }
    const summary = _M0FP215Sam_2dHui_2ddot9moon_2dzk19build__run__summary(_r1cs, _witness, verified);
    const r1cs_svg = _M0FP215Sam_2dHui_2ddot9moon_2dzk25render__r1cs__svg_2einner(_r1cs, _witness);
    const pairing_svg = _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__pairing__svg(_r1cs.name, _r1cs.constraints.len, _r1cs.num_wires, _r1cs.num_public, verified, proof);
    const _tmp$21 = { _0: "ok", _1: _M0DTPC14json4Json4True__ };
    const _tmp$22 = { _0: "verified", _1: verified ? _M0DTPC14json4Json4True__ : _M0DTPC14json4Json5False__ };
    const _p$3 = tamper_pi_a !== 0;
    const _tmp$23 = { _0: "tampered", _1: _p$3 ? _M0DTPC14json4Json4True__ : _M0DTPC14json4Json5False__ };
    const _tmp$24 = { _0: "vk", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk21vk__to__snarkjs__json(_vk) };
    const _tmp$25 = { _0: "proof", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk24proof__to__snarkjs__json(proof) };
    const _tmp$26 = { _0: "public", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk33public__inputs__to__snarkjs__json(pub_in) };
    const _tmp$27 = { _0: "summary", _1: _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__report__json(summary) };
    const _tmp$28 = { _0: "r1cs_svg", _1: new _M0DTPC14json4Json6String(r1cs_svg) };
    const _tmp$29 = { _0: "pairing_svg", _1: new _M0DTPC14json4Json6String(pairing_svg) };
    const _p$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__report__text(summary);
    const _tmp$30 = { _0: "text", _1: new _M0DTPC14json4Json6String(_p$4) };
    const _p$5 = _M0FP215Sam_2dHui_2ddot9moon_2dzk24render__report__markdown(summary);
    const _bind$24 = [_tmp$21, _tmp$22, _tmp$23, _tmp$24, _tmp$25, _tmp$26, _tmp$27, _tmp$28, _tmp$29, _tmp$30, { _0: "markdown", _1: new _M0DTPC14json4Json6String(_p$5) }];
    const obj = _M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind$24, 0, 11), undefined);
    return _M0MPC14json4Json17stringify_2einner(new _M0DTPC14json4Json6Object(obj), false, 0, undefined);
  }
  return _M0FP315Sam_2dHui_2ddot9moon_2dzk3web9json__err(_try_err);
}
function _M0FP315Sam_2dHui_2ddot9moon_2dzk3web29verify__snarkjs__bundle__json(vk_json, public_json, proof_json) {
  let _try_err;
  _L: {
    const _bind = _M0FP215Sam_2dHui_2ddot9moon_2dzk22vk__from__snarkjs__str(vk_json);
    let vk;
    if (_bind.$tag === 1) {
      const _ok = _bind;
      vk = _ok._0;
    } else {
      const _err = _bind;
      _try_err = _err._0;
      break _L;
    }
    const _bind$2 = _M0FP215Sam_2dHui_2ddot9moon_2dzk34public__inputs__from__snarkjs__str(public_json);
    let pub_in;
    if (_bind$2.$tag === 1) {
      const _ok = _bind$2;
      pub_in = _ok._0;
    } else {
      const _err = _bind$2;
      _try_err = _err._0;
      break _L;
    }
    const _bind$3 = _M0FP215Sam_2dHui_2ddot9moon_2dzk25proof__from__snarkjs__str(proof_json);
    let proof;
    if (_bind$3.$tag === 1) {
      const _ok = _bind$3;
      proof = _ok._0;
    } else {
      const _err = _bind$3;
      _try_err = _err._0;
      break _L;
    }
    const _bind$4 = _M0FP215Sam_2dHui_2ddot9moon_2dzk15groth16__verify(vk, pub_in, proof);
    let verified;
    if (_bind$4.$tag === 1) {
      const _ok = _bind$4;
      verified = _ok._0;
    } else {
      const _err = _bind$4;
      _try_err = _err._0;
      break _L;
    }
    const pairing_svg = _M0FP215Sam_2dHui_2ddot9moon_2dzk20render__pairing__svg("external-snarkjs", 0, vk.ic.len, pub_in.len, verified, proof);
    const _tmp$2 = { _0: "ok", _1: _M0DTPC14json4Json4True__ };
    const _tmp$3 = { _0: "verified", _1: verified ? _M0DTPC14json4Json4True__ : _M0DTPC14json4Json5False__ };
    const _p$2 = pub_in.len + 0;
    const _p$3 = undefined;
    const _bind$5 = [_tmp$2, _tmp$3, { _0: "num_public", _1: new _M0DTPC14json4Json6Number(_p$2, _p$3) }, { _0: "pairing_svg", _1: new _M0DTPC14json4Json6String(pairing_svg) }];
    const obj = _M0MPB3Map3MapGsRPC14json4JsonE(new _M0TPB9ArrayViewGUsRPC14json4JsonEE(_bind$5, 0, 4), undefined);
    return _M0MPC14json4Json17stringify_2einner(new _M0DTPC14json4Json6Object(obj), false, 0, undefined);
  }
  return _M0FP315Sam_2dHui_2ddot9moon_2dzk3web9json__err(_try_err);
}
(() => {
  _M0FP315Sam_2dHui_2ddot9moon_2dzk3web22register__browser__api(_M0FP315Sam_2dHui_2ddot9moon_2dzk3web20prove__circuit__json, _M0FP315Sam_2dHui_2ddot9moon_2dzk3web29verify__snarkjs__bundle__json);
})();
