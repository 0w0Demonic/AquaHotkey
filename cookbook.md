# Cookbook

Apart from its [extension methods framework](./docs/core.md), AquaHotkey also helps you write programs faster by doing a tiny bit of everything.

There's a huge bit of documentation to cover all of the features in this library, so this is why this document aims to show you the most useful features in every-day use.

An unordered list of - in my opinion - the most useful features:

- [duck types](./docs/Base/DuckTypes.md)
- [object equality](./docs/Base/Eq.md)
- [`.ToString()` methods](./docs/Base/ToString.md)
- [generic collections](./docs/Collections/Generic/overview.md) 
- [`HashMap`](./docs/Collections/HashMap.md) and [`HashSet`](./docs/Collections/HashSet.md)
- [JSON parser/serializer](./src/IO/Json.ahk) 
- [interface types and their methods](./docs/Interfaces/overview.md)
- [`Stream`s](./docs/Stream/Stream.md)
- [String methods](./docs/String/overview.md)

## Duck Types

Also see: [Duck Types](./docs/Base/DuckTypes.md)

With AquaHotkey, you're able to declare types not just by their class and subclasses, but by its shape (e.g. an object's properties) and any other kinds of characteristics. This feature is comparable to pattern matching in other programming languages.

In places where you'd normally use the `is` keyword, you use the `.Is()` method instead.

Syntax: `A.Is(B)`

```autohotkey
Person := {
    Name: String,
    Age: Integer
}

Mira := {
    Name: "Mira",
    Age: 23
}

Mira.Is(Person) ; true

; same as...
Person.IsInstance(Mira) ; also true
```

In the example above, the `Person` object is being used as a type. To be of instance `Person`, an object must have the two properties `Name` and `Age` with the appropriate data types.

The method `.IsInstance(Obj?)` implemented on whatever is used as the pattern determines how the pattern matching works. For more information, see the `/Base/DuckTypes` reference.

## Object Equality

Also see: [`<Base/Eq>`](./docs/Base/Eq.md)

The `.Eq(Other)` method determines whether something is equal to whatever object is calling. In AquaHotkey, this is implemented across all built-in types and goes beyond what is covered by `==` and `===`.

```autohotkey
Obj1 := { Foo: "bar" }
Obj2 := { Foo: "bar" }

MsgBox(Obj1 == Obj2)  ; false (not the same reference)
MsgBox(Obj1.Eq(Obj2)) ; true (same set of properties and values, same base object)
```

To implement your own equality checks, simply implement an `.Eq()` on your class. This is especially useful when dealing with collections (e.g. arrays) because you are provided with various `.Contains...()` methods.

Also see [interface types](#interface-types).

```autohotkey
; these methods use `.Eq()` under the hood

[1, 6, 3, 2].IndexOf(6)        ; 2
[1, 2, 3].ContainsAny(3, 4, 5) ; true
```

Specify how object equality works, and you'll be able to use the `.Contains...()` methods.

## `.ToString()` Methods

Not a lot more to say - extremely useful for debugging.

Instead of having to rely on huge `ToString()` functions and making changes each time you create a new class, implement a `ToString()` method for your class instead.

```autohotkey
MsgBox Whatever.ToString()

; { Name: "The Simpsons", Members: [ { Name: "Homer", Age: ...
```

Hint: the easiest way to write these is to throw everything you want as output into a temporary object, and then call `.ToString()` on it. No need to reinvent the wheel.

```autohotkey
class ... {
    ToString() => { Name: this.Name, Data: this.Data }.ToString()
}
```

If not further specified, AquaHotkey will try to figure out something reasonable to print out as string for you.

## Generic Collections

Also see [generic collections](./docs/Collections/Generic/overview.md).

Regular `Array` and `Map`, but type-checked (`GenericArray` and `GenericMap`). If you insert an element with the wrong type into the collection, an error is thrown.

To use these collections you must first create a

```autohotkey
MapClass   := Map.OfType(Integer, String)()
ArrayClass := String[]
```

The syntax behind creating type-checked arrays is very hacky - "calling a class with brackets" creates a type-checked array class of that class. It almost looks like it's a builtin, but it isn't. If you're curious: for this to work, there exists a method `Class.__Item[]`.

```autohotkey
IntegerArrayClass := Integer[]
IntegerArray := IntegerArrayClass(1, 2, 3, 4)

; or, in short:
IA := Integer[](1, 2, 3, 4)
```

[Duck types](#duck-types) and [object equality](#object-equality) works as you might expect.

```autohotkey
; true
Integer[](1, 2, 3, 4).Eq([1, 2, 3, 4])

; true
[1, 2, 3].Is(Integer[]) ; <-- remember, `Integer[]` creates a subclass of `GenericArray`
```

## HashMap and HashSet

A simple hashtable implementation that works with any object that implements `.Eq()` and `.Hash()`.

```autohotkey
Obj1 := { foo: "bar" }
Obj2 := { foo: "bar" }

HM := HashMap(Obj1, 42)
HM.Has(Obj2) ; true
```

Using a HashMap or HashSet can be very useful whenever the key is something more complicated than a string or object reference. As long as `.Hash()` and `.Eq()` are properly implemented, you can use pretty much any object as key.

## JSON

AquaHotkey also implements functionality for JSON.

The primary goal was developer experience: With this parser, you're able to reconstruct complex AHK objects from JSON.

```autohotkey
'{ "FirstName": "John", "LastName": "Doe" }'.ParseJson(Person)
; ==> Person { FirstName = "John", LastName = "Doe" }

class Person {
    __New(FirstName, LastName) {
        this.FirstName := FirstName
        this.LastName := LastName
    }

    static CastFromJson(&Val) {
        Val := this(Val["FirstName"], Val["LastName"])
    }
}

; alternatively:
; - `Json(Person).Load(' ... ')`
; - `Json.Load(' ... ', Person)`
```

Note: **the parser's performance is mediocre at best**. Although the convenient object reconstruction makes up for it, if that's what you need. When in doubt, you should try it out first, and replace it with a faster implementation if necessary ( ... or use a different programming language ;) ).

Also see [the binary serializer](./docs/IO/Serializer.md), it's extremely useful for lossless serialization of AHK objects (with the expense of being unreadable by a human).

## Interface Types

AquaHotkey introduces classes that sit right below built-in classes (e.g. `IArray` between `Array` and `Object`) to give them additional features, and to act as an "abstract base class".

Example:

```
       extends from           extends from
Array --------------> IArray --------------> Object
```

The reason for this change is that AquaHotkey defines various classes that implement array-like data structures, but don't directly inherit from `Array`. Letting `Array` and any array-like classes both be subclasses of `IArray` seems like the right choice here.

With the help of interface classes, you can define what a type *is* and *isn't*, and introduce default methods that work on each array-like object.

Interface types:

- `IArray`
- `IMap`
- `ISet`
- `IBuffer`

Classes `Enumerable1` and `Enumerable2` are mixins that contain methods which work on everything that is enumerable (`for Index in Obj { ... }`).

## Streams

Also see [Streams](./docs/Stream/overview.md).

This is by far my personal favorite.

Streams are what happens when you stop writing for-loops and start thinking in pipelines. They're lazy, expressive, and powerful; Perfect for anyone who wants to slice, filter, and map data without boilerplate.

```ahk
Array(1, 2, 3, 4, 5, 6).Stream()
    .RetainIf(x => x > 2)
    .ForEach(MsgBox)
```

They're lazily evaluated, i.e., nothing happens until you hit something like `.ToArray()` or `.ForEach()`. That means fewer less operations done overall (if you know what you're doing), and a much cleaner mental model.

To make the most use out of streams, you should try to "filter left". In other words, try to cut down on elements as soon as possible.

A very interesting quirk of streams is that they can be *infinite* in size, because the element need not necessarily exist before you start iterating.

The following stream is infinite. Whenever a new element is requested, it calls the given *supplier function* and gives back its return value as new element.

```ahk
; <"foo", "foo", "foo", "foo", "foo", "foo", "foo", ...>
Stream.Repeat("foo")
```

You can turn infinite streams into finite ones, e.g. by using `.Limit(x)` or `.TakeWhile(Condition)`.

```ahk
; <1, 2, 3, 4, ..., 99>
Stream.Iterate(1, PlusOne).TakeWhile(LessThan100)
```

## String Methods

Also see [String - module overview](./docs/String/overview.md).

Strings are used everywhere. The chance is large you'll find something useful:

```autohotkey
"example".Surround("[", "]") ; "[example]"
"a".Repeat(10) ; "aaaaaaaaaa"

for Char in "Hello" {
    ...
}
; alternatively, with <Stream/Stream>:
"Hello".Stream().ForEach(Char => ...)

" example ".Trim() ; "example"
"ahk".ToUpper() ; "AHK"

"".IsEmpty ; true

"test".Contains("e") ; true

; --> RegExMatchInfo<"123">
Match := "test123".Match("\d+")

"Hello, world!".After(" ") ; "world!"
```

