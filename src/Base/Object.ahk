#Include "%A_LineFile%\..\..\Core\AquaHotkey.ahk"

/**
 * Object utilities, mostly for the creation of new properties.
 * 
 * For the sake of convenience, properties are defined in `Any`. This is
 * because e.g. `Number.Prototype` is an object (`IsObject(Number.Prototype)`),
 * yet it doesn't own object properties.
 * 
 * @module  <Base/Object>
 * @author  0w0Demonic
 * @see     https://www.github.com/0w0Demonic/AquaHotkey
 */
class AquaHotkey_Object extends AquaHotkey {
    ;@region static __New()

    static __New() {
        this.Requires(
            AquaHotkey_cfg_OverrideObjectConstructor?,
            "Object.Prototype.__New")
        
        super.__New()
    }

    ;@endregion
    ;---------------------------------------------------------------------------
    ;@region Any

    class Any {
        ;@region static __New()

        static __New() {
            Proto := this.Prototype
            DefineMethod(Proto, "BindMethod",  ObjBindMethod)
            DefineMethod(Proto, "OwnProps",    ObjOwnProps)
            DefineMethod(Proto, "DefineProps", DefineProps)
            DefineMethod(Proto, "GetPropDesc", GetPropDesc)
            DefineMethod(Proto, "OwnerOfProp", OwnerOfProp)

            for Name in ["DefineProp", "DeleteProp",
                         "GetOwnPropDesc", "HasOwnProp"]
            {
                DefineProp(Proto, Name, GetOwnPropDesc(Object.Prototype, Name))
            }
        }

        ;@endregion
        ;-----------------------------------------------------------------------
        ;@region General

        /**
         * Creates a `BoundFunc` which calls a method `MethodName` bound to this
         * particular instance, followed by zero or more arguments `Args*`.
         * 
         * @inlined
         * @param   {String}  MethodName  the name of a method
         * @param   {Any*}    Args        zero or more additional arguments
         * @returns {BoundFunc}
         * @example
         * Arr       := Array()
         * PushToArr := Arr.BindMethod("Push")
         * PushToArr("Hello, world!")
         */
        BindMethod(MethodName, Args*) => ObjBindMethod(this, MethodName, Args*)

        /**
         * Sets the base of this object.
         * 
         * @param   {Any}  BaseObj  the new base of this object
         * @returns {this}
         * @example
         * class Foo {
         * 
         * }
         * 
         * Obj := Object().SetBase(Foo.Prototype)
         * MsgBox(Obj is Foo) ; true
         */
        SetBase(BaseObj) {
            ObjSetBase(this, BaseObj)
            return this
        }

        ;@endregion
        ;-----------------------------------------------------------------------
        ;@region DefineProp

        /**
         * "Transforms" a property by applying the given mapper function to
         * the property descriptor. This method returns the previously defined
         * property descriptor.
         * 
         * ```ahk
         * Mapper(PropDesc: Object, Args: Any*) => Object
         * ```
         * 
         * @param   {String}  PropName  name of the property
         * @param   {Func}    Mapper    the mapper function
         * @returns {Object}
         * @example
         * WithLogging(PropDesc, Message) {
         *     return { Call: WithLogging }
         * 
         *     WithLogging(Args*) {
         *         OutputDebug(Message)
         *         return (PropDesc.Call)(Args*)
         *     }
         * }
         * 
         * Target := Array.Prototype
         * PropName := "Pop"
         * Previous := Target.TransformProp(PropName, WithLogging, "Pop!!!")
         * 
         * Array(1).Pop() ; (calls our new property)
         */
        TransformProp(PropName, Mapper, Args*) {
            GetMethod(Mapper,, 1 + Args.Length)
            PropDesc := GetOwnPropDesc(this, PropName)
            DefineProp(this, PropName, Mapper(PropDesc, Args*))
            return PropDesc
        }

        /**
         * Defines zero or more properties.
         * 
         * `Props` is required to be a plain object.
         * 
         * @inlined
         * @param   {Object}  Props  object containing property descriptors
         * @returns {this}
         * @example
         * this.DefineProps({
         *     Capacity: Constant(16),
         *     SayHello: Method((_) => MsgBox("Hello, world!"))
         *     ...
         * })
         */
        DefineProps(Props) => DefineProps(this, Props)

        ;@endregion
        ;-----------------------------------------------------------------------
        ;@region .GetOwnPropDesc()

        /**
         * Returns the property descriptor of the object like
         * `.GetOwnPropDesc()`, but regardless where it is inherited. Returns
         * `false`, if unable to find property.
         * 
         * @inlined
         * @param   {String}  PropName  name of the property
         * @returns {Object|false}
         * @see {@link AquaHotkey_DuckTypes}
         * @example
         * ; --> { Call: AquaHotkey_DuckTypes.Any.Prototype.Is }
         * (42).GetPropDesc("Is")
         */
        GetPropDesc(PropName) => GetPropDesc(this, PropName)

        /**
         * Returns the object that owns property `PropName`.
         * 
         * If the object does not have the specified property, this method
         * returns `false`
         * 
         * @inlined
         * @param   {String}  PropName  name of the property
         * @returns {Object|false}
         * @example
         * Arr := [1, 2]
         * Arr.OwnerOfProp("Length")     ; ==> Array.Prototype
         * Arr.OwnerOfProp("DefineProp") ; ==> Object.Prototype
         */
        OwnerOfProp(PropName) => OwnerOfProp(this, PropName)

        ;@endregion
        ;-----------------------------------------------------------------------
        ;@region Delegates

        /**
         * Defines a new property with the given name and property descriptor.
         * 
         * @inlined
         * @param   {String}  Name  name of the property
         * @param   {Object}  Desc  property descriptor
         * @returns {this}
         */
        DefineProp(Name, Desc) => ({}.DefineProp)(this, Name, Desc)

        /**
         * Deletes a property by name.
         * 
         * @inlined
         * @param   {String}  Name  name of the property
         * @returns {Object}
         */
        DeleteProp(Name) => ({}.DeleteProp)(this, Name)

        /**
         * Returns a descriptor for a given property, compatible with
         * {@link Object#DefineProp}.
         * 
         * @inlined
         * @param   {String}  Name  name of the property
         * @returns {Object}
         */
        GetOwnPropDesc(Name) => ({}.GetOwnPropDesc)(this, Name)

        /**
         * Determines whether this object owns a property with the specified
         * name.
         * 
         * @inlined
         * @param   {String}  Name  name of the property
         * @returns {Boolean}
         */
        HasOwnProp(Name) => ({}.HasOwnProp)(this, Name)

        /**
         * Enumerates the object's own properties.
         * 
         * @inlined
         * @returns {Enumerator}
         */
        OwnProps() => ObjOwnProps(this)

        ;@endregion
    }

    ;@endregion
    ;---------------------------------------------------------------------------
    ;@region Object

    class Object {
        ;@region WithBase()

        /**
         * Creates a new object with the specified base object.
         * 
         * This method can only be called directly by the `Object` class, and
         * no subclasses.
         * 
         * The second parameter `PropsObj` declares properties that should be
         * defined for the new object.
         * 
         * @param   {Object}   BaseObj   the base object
         * @param   {Object?}  PropsObj  properties to define for the object
         * @returns {Object}
         * @see {@link DefineProps()}
         * @example
         * BaseObj     := Object()
         * DerivingObj := Object.WithBase(BaseObj)
         * 
         * DerivingObj := Object.WithBase(BaseObj, {
         *     Prop1: { Value: 42 },
         *     Prop2: { Get: (_) => "getter prop" }
         * })
         */
        static WithBase(BaseObj, PropsObj := {}) {
            if (this != Object) {
                throw TypeError("Expected this static method to be called by 'Object', not by a subclass.",,
                    "class " . this.Prototype.__Class)
            }
            return DefineProps({ base: BaseObj }, PropsObj)
        }

        ;@endregion
        ;-----------------------------------------------------------------------
        ;@region Assign()

        /**
         * Copies all properties found in `Sources*` into the `Target` object.
         * 
         * Supported parameters are plain objects and pairs of property
         * key/value. Uses getter/setter functions, if that's how the property
         * was defined.
         * 
         * @returns {Object}
         * @example
         * Arr := [ { c: 1 }, { d: 2 } ]
         * Object.Assign(Obj, "a", "b", { c: "d" }, Arr*)
         * ;                  \______/   \______/   \__/
         * ;                    KVPs       obj      objs (through varargs)
         */
        static Assign(Target, Sources*) {
            if (this != Object) {
                throw TypeError(
                    "Expected this static method to be called directly by 'Object', not by a subclass", -2,
                    this.Prototype.__Class . ".Assign(...)")
            }
            if (!IsObject(Target)) {
                throw TypeError("Expected an Object",, Type(Target))
            }
            Enumer := Sources.__Enum(1)
            while (Enumer(&A)) {
                if (ObjGetBase(A) == Object.Prototype) {
                    ; plain object: iterate thru its props
                    for PropName in ObjOwnProps(A) {
                        PropDesc := GetPropDesc(A, PropName)
                        if (ObjHasOwnProp(PropDesc, "Value")
                         || ObjHasOwnProp(PropDesc, "Get"))
                        {
                            Target.%PropName% := A.%PropName%
                        }
                    }
                    ; `A` is assumed to be a property key at this point
                } else if (IsObject(A) || !(A is Primitive)) {
                    throw TypeError("Expected a String or plain Object",, Type(A))
                } else if (!Enumer(&B)) {
                    throw ValueError("Expected value for property",, A)
                } else {
                    ; assign KVP
                    Target.%A% := B
                }
            }
            return Target
        }

        ;@endregion
        ;-----------------------------------------------------------------------
        ;@region __New()

        /**
         * Allows you to use the regular `Object()` constructor just like
         * {@link AquaHotkey_ObjectAssign.Object.Assign() `Object.Assign`}.
         * 
         * Requires {@link AquaHotkey_cfg_OverrideObjectConstructor}.
         * 
         * @param   {Any*}  Sources  KVPs or plain objects
         * @see {@link AquaHotkey_ObjectAssign.Object.Assign()}
         * @example
         * #Include <AquaHotkey\cfg\OverrideObjectConstructor>
         * 
         * Arr := [ { c: 1 }, { d: 2 } ]
         * Obj := Object("a", "b", { c: "d" }, Arr*)
         * ;             \______/   \______/   \__/
         * ;               KVPs       obj      objs (through varargs)
         */
        __New(Sources*) {
            Object.Assign(this, Sources*)
        }

        ;@endregion
    }

    ;@endregion
}
