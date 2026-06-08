// Copyright (C) 2025 Hironori Ishibashi
//
// This work is free. You can redistribute it and/or modify it under the
// terms of the Do What The Fuck You Want To Public License, Version 2,
// as published by Sam Hocevar. See below for more details.
//
// --------------------------------------------------------------------
//
//            DO WHAT THE FUCK YOU WANT TO PUBLIC LICENSE
//                    Version 2, December 2004
//
// Copyright (C) 2004 Sam Hocevar <sam@hocevar.net>
//
// Everyone is permitted to copy and distribute verbatim or modified
// copies of this license document, and changing it is allowed as long
// as the name is changed.
//
//            DO WHAT THE FUCK YOU WANT TO PUBLIC LICENSE
//   TERMS AND CONDITIONS FOR COPYING, DISTRIBUTION AND MODIFICATION
//
//  0. You just DO WHAT THE FUCK YOU WANT TO.

// The type of ChobitSexpr.
type t

// Header of ChobitSexpr.
// Atom(size of atom)
// Cons(size of car)
type sexprHeader = | @as(0) Nil | @as(1) Atom(int) | @as(2) Cons(int)

// Creates ChobitSexpr from Uint8Array.
//
// - 1st arg: Source object.
// - Return: ChobitSexpr.
let fromUint8Array: Uint8Array.t => t

// ChobitSexpr as Uint8Array.
//
// - 1st arg: ChobitSexpr.
// - Return: Uint8Array.
let toUint8Array: t => Uint8Array.t

// Creates ChobitSexpr from Uint8Array.
//
// - 1st arg: ArrayBuffer.
// - 2nd arg: start of sexpr in buffer.
// - 3rd arg: end of sexpr in buffer.
// - Return: ChobitSexpr.
let fromBuffer: (ArrayBuffer.t, int, int) => t

// ChobitSexpr as Uint8Array.
//
// - 1st arg: ChobitSexpr
// - Return: (ArrayBuffer, start of sexpr, end of sexpr)
let buffer: t => (ArrayBuffer.t, int, int)

// Gets header.
//
// - 1st arg: ChobitSexpr
// - Return: Header
let getHeader: t => option<sexprHeader>

// Sexpr is Nil or not.
//
// - 1st arg: ChobitSexpr.
// - Return: Sexpr is Nil or not.
let isNil: t => bool

// Sexpr is Atom or not.
//
// - 1st arg: ChobitSexpr.
// - Return: Sexpr is Atom or not.
let isAtom: t => bool

// Sexpr is Cons or not.
//
// - 1st arg: ChobitSexpr.
// - Return: Sexpr is Cons or not.
let isCons: t => bool

// If sexpr is atom, returns length. Otherwise None.
//
// - 1st arg: ChobitSexpr.
// - Return: Length of atom.
let getAtomLength: t => option<int>

// If sexpr is atom, returns atom data. Otherwise None.
//
// - 1st arg: ChobitSexpr.
// - Return: Atom data.
let getAtom: t => option<Uint8Array.t>

// If sexpr is cons, returns car sexpr. Otherwise None.
//
// - 1st arg: ChobitSexpr.
// - Return: Car sexpr.
let getCar: t => option<t>

// If sexpr is cons, returns cdr sexpr. Otherwise None.
//
// - 1st arg: ChobitSexpr.
// - Return: Cdr sexpr.
let getCdr: t => option<t>

// If sexpr is cons, returns car and cdr sexpr. Otherwise None.
//
// - 1st arg: ChobitSexpr.
// - Return: (car, cdr).
let getCarCdr: t => option<(t, t)>

// If sexpr is list, executes callback function for eacy car sexpr.
//
// - 1st arg: ChobitSexpr.
// - 2nd arg: Callback function.
// - Return: Last cdr sexpr.
let forEach: (t, t => unit) => t
