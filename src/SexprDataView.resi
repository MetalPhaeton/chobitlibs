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

/// The type off SexprDataView
type t

// If sexpr is atom, returns atom data as data view. Otherwise None.
//
// - 1st arg: ChobitSexpr.
// - Return: Data view.
let getDataView: ChobitSexpr.t => option<t>

// Gets size of data view.
//
// - 1st arg: Sexpr data view
// - Return: Byte size of data view.
let byteSize: t => int

// Gets int 8 value from data view.
//
// - 1st arg: Sexpr data view
// - Return: Int 8 value.
let getI8: t => option<int> 

// Sets int 8 value to data view.
//
// - 1st arg: Sexpr data view
// - 2nd arg: Int 8 value.
// - Return: Success or not.
let setI8: (t, int) => bool 

// Gets unsigned int 8 value from data view.
//
// - 1st arg: Sexpr data view
// - Return: Unsigned int 8 value.
let getU8: t => option<int> 

// Sets unsigned int 8 value to data view.
//
// - 1st arg: Sexpr data view
// - 2nd arg: Unsigned int 8 value.
// - Return: Success or not.
let setU8: (t, int) => bool 

// Gets int 16 value from data view.
//
// - 1st arg: Sexpr data view
// - Return: Int 16 value.
let getI16: t => option<int> 

// Sets int 16 value to data view.
//
// - 1st arg: Sexpr data view
// - 2nd arg: Int 16 value.
// - Return: Success or not.
let setI16: (t, int) => bool 

// Gets unsigned int 16 value from data view.
//
// - 1st arg: Sexpr data view
// - Return: Unsigned int 16 value.
let getU16: t => option<int> 

// Sets unsigned int 16 value to data view.
//
// - 1st arg: Sexpr data view
// - 2nd arg: Unsigned int 16 value.
// - Return: Success or not.
let setU16: (t, int) => bool 

// Gets int 32 value from data view.
//
// - 1st arg: Sexpr data view
// - Return: Int 32 value.
let getI32: t => option<int> 

// Sets int 32 value to data view.
//
// - 1st arg: Sexpr data view
// - 2nd arg: Int 32 value.
// - Return: Success or not.
let setI32: (t, int) => bool 

// Gets unsigned int 32 value from data view.
//
// - 1st arg: Sexpr data view
// - Return: Unsigned int 32 value.
let getU32: t => option<int> 

// Sets unsigned int 32 value to data view.
//
// - 1st arg: Sexpr data view
// - 2nd arg: Unsigned int 32 value.
// - Return: Success or not.
let setU32: (t, int) => bool 

// Gets int 64 value from data view.
//
// - 1st arg: Sexpr data view
// - Return: Int 64 value.
let getI64: t => option<bigint> 

// Sets int 64 value to data view.
//
// - 1st arg: Sexpr data view
// - 2nd arg: Int 64 value.
// - Return: Success or not.
let setI64: (t, bigint) => bool 

// Gets unsigned int 64 value from data view.
//
// - 1st arg: Sexpr data view
// - Return: Unsigned int 64 value.
let getU64: t => option<bigint> 

// Sets unsigned int 64 value to data view.
//
// - 1st arg: Sexpr data view
// - 2nd arg: Unsigned int 64 value.
// - Return: Success or not.
let setU64: (t, bigint) => bool 

// Gets float 32 value from data view.
//
// - 1st arg: Sexpr data view
// - Return: Float 32 value.
let getF32: t => option<float> 

// Sets float 32 value to data view.
//
// - 1st arg: Sexpr data view
// - 2nd arg: Float 32 value.
// - Return: Success or not.
let setF32: (t, float) => bool 

// Gets float 64 value from data view.
//
// - 1st arg: Sexpr data view
// - Return: Float 64 value.
let getF64: t => option<float> 

// Sets float 64 value to data view.
//
// - 1st arg: Sexpr data view
// - 2nd arg: Float 64 value.
// - Return: Success or not.
let setF64: (t, float) => bool 
