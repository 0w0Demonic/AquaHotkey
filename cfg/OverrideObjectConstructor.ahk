/**
 * @config
 * 
 * A marker class for overriding the default object constructor
 * (i.e. `Object()`) with `Object.Assign()`.
 * 
 * This is an opt-in feature.
 * 
 * @module  <cfg/OverrideObjectConstructor>
 * @author  0w0Demonic
 * @see     https://www.github.com/0w0Demonic/AquaHotkey
 * @example
 * #Include <AquaHotkey/src/Objects/ObjectAssign>
 * #Include <AquaHotkey/cfg/OverrideObjectConstructor>
 * ; create objects like with `Object.Assign()`, but with regular
 * ; `Object(Args*)`:
 * ; 
 * Arr := [ { c: 2 }, { d: 3 } ]
 * Object("foo", "bar", { a: "b" }, Arr*)
 * ; 
 * ; => { foo: "bar", a: "b", c: 2, d: 3 }
 */
class AquaHotkey_cfg_OverrideObjectConstructor extends Any {
}
