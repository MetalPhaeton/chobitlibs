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

// The type of ChobitSexprBuf
type rec t =
  | @as(0) Empty
  | @as(1) Completed(ChobitSexpr.t)
  | @as(2) Car
  | @as(3) Cdr(ChobitSexpr.t)
  | @as(4) List(array<ChobitSexpr.t>)

// Creates ChobitSexprBuf.
//
// - Return: ChobitSexprBuf of 'Empty' mode.
let createChobitSexprBuf: unit => t

// ChobitSexprBuf is 'Empty' mode or not
//
// - 1st arg: ChobitSexprBuf
// - Return: Is 'Empty' mode or not.
let isEmpty: t => bool

// ChobitSexprBuf is 'Completed' mode or not
//
// - 1st arg: ChobitSexprBuf
// - Return: Is 'Completed' mode or not.
let isCompleted: t => bool

// ChobitSexprBuf is 'BuildingCar' mode or not
//
// - 1st arg: ChobitSexprBuf
// - Return: Is 'BuildingCar' mode or not.
let isBuildingCar: t => bool

// ChobitSexprBuf is 'BuildingCdr' mode or not
//
// - 1st arg: ChobitSexprBuf
// - Return: Is 'BuildingCdr' mode or not.
let isBuildingCdr: t => bool

// ChobitSexprBuf is 'BuildingList' mode or not
//
// - 1st arg: ChobitSexprBuf
// - Return: Is 'BuildingList' mode or not.
let isBuildingList: t => bool

// If 'Completed' mode, return sexpr. Otherwise None.
//
// - 1st arg: ChobitSexprBuf
// - Return: ChobitSexpr.
let getSexpr: t => option<ChobitSexpr.t>

// If 'Empty' mode, pushes sexpr and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: Sexpr to push
// - Return: Self.
let pushSexpr: (t, ChobitSexpr.t) => t

// If 'Empty' mode, pushes nil and returns self.
//
// - 1st arg: ChobitSexprBuf
// - Return: Self.
let pushNil: t => t

// If 'Empty' mode, pushes data and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: Data to push
// - Return: Self.
let pushAtom: (t, Uint8Array.t) => t

// If 'Empty' mode, changes mode into building cons.
//
// - 1st arg: ChobitSexprBuf
// - Return: Self.
let buildCons: t => t

// If 'BuildingCar' mode, pushes sexpr as car.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: Sexpr to push
// - Return: Self.
let pushCar: (t, ChobitSexpr.t) => t

// If 'BuildingCdr' mode, pushes sexpr as cdr.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: Sexpr to push
// - Return: Self.
let pushCdr: (t, ChobitSexpr.t) => t

// If 'Empty' mode, changes mode into building cons.
//
// - 1st arg: ChobitSexprBuf
// - Return: Self.
let buildList: t => t

// If 'BuildingList' mode, pushes sexpr.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: Sexpr to push
// - Return: Self.
let pushItem: (t, ChobitSexpr.t) => t

// If 'BuildingList' mode, pushes sexpr as last cdr.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: Sexpr to push as last cdr. If None, then pushes nil.
// - Return: Self.
let finishList: (t, ~lastSexpr: ChobitSexpr.t=?) => t

// If 'Empty' mode, pushes int 8 value and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: int 8 value to push
// - Return: Self.
let pushI8: (t, int) => t

// If 'Empty' mode, pushes unsigned int 8 value and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: unsigned int 8 value to push
// - Return: Self.
let pushU8: (t, int) => t

// If 'Empty' mode, pushes int 16 value and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: int 16 value to push
// - Return: Self.
let pushI16: (t, int) => t

// If 'Empty' mode, pushes unsigned int 16 value and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: unsigned int 16 value to push
// - Return: Self.
let pushU16: (t, int) => t

// If 'Empty' mode, pushes int 32 value and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: int 32 value to push
// - Return: Self.
let pushI32: (t, int) => t

// If 'Empty' mode, pushes unsigned int 32 value and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: unsigned int 32 value to push
// - Return: Self.
let pushU32: (t, int) => t

// If 'Empty' mode, pushes int 64 value and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: int 64 value to push
// - Return: Self.
let pushI64: (t, bigint) => t

// If 'Empty' mode, pushes unsigned int 64 value and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: unsigned int 64 value to push
// - Return: Self.
let pushU64: (t, bigint) => t

// If 'Empty' mode, pushes float 32 value and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: float 32 value to push
// - Return: Self.
let pushF32: (t, float) => t

// If 'Empty' mode, pushes float 64 value and returns self.
//
// - 1st arg: ChobitSexprBuf
// - 2nd arg: float 64 value to push
// - Return: Self.
let pushF64: (t, float) => t
