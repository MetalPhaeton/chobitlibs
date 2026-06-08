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

@send external getU32: (DataView.t, int, bool) => int = "getUint32"

type t = Uint8Array.t
type sexprHeader = | @as(0) Nil | @as(1) Atom(int) | @as(2) Cons(int)

let fromUint8Array: Uint8Array.t => t = (ary) => ary

let toUint8Array: t => Uint8Array.t = (sexpr) => sexpr

let fromBuffer: (ArrayBuffer.t, int, int) => t =
  (buf, offset, len) => Uint8Array.fromBuffer(
    buf,
    ~byteOffset = offset,
    ~length = len
  )

let buffer: t => (ArrayBuffer.t, int, int) =
  (sexpr) => (
    sexpr->TypedArray.buffer,
    sexpr->TypedArray.byteOffset,
    sexpr->TypedArray.length
  )

let notConsFlag: int = 0x7f_ff_ff_ff
let headerSize: int = 4

let arrayToHeadDataView: Uint8Array.t => option<DataView.t> = (ary) => {
  let len = ary->TypedArray.byteLength

  if len >= 4 {
    Some(DataView.fromBuffer(
      ary->TypedArray.buffer,
      ~byteOffset = ary->TypedArray.byteOffset,
      ~length = headerSize
    ))
  } else {
    None
  }
}

let dataViewToSexprHeader: DataView.t => sexprHeader = (view) => {
  let size = view->getU32(0, true)

  if size === 0 {
    Nil
  } else if Int.bitwiseAnd(size, notConsFlag) === size {
    Atom(size)
  } else {
    Cons(Int.bitwiseAnd(size, notConsFlag))
  }
}

let getHeader: t => option<sexprHeader> =
  (sexpr) => sexpr->arrayToHeadDataView->Option.map(
    (view) => view->dataViewToSexprHeader
  )

let isNil: t => bool =
  (sexpr) => switch sexpr->getHeader {
    | None => false
    | Some(header) => switch header {
      | Nil => true
      | _ => false
    }
  }

let isAtom: t => bool =
  (sexpr) => switch sexpr->getHeader {
    | None => false
    | Some(header) => switch header {
      | Atom(_) => true
      | _ => false
    }
  }

let isCons: t => bool =
  (sexpr) => switch sexpr->getHeader {
    | None => false
    | Some(header) => switch header {
      | Cons(_) => true
      | _ => false
    }
  }

let getAtomLength: t => option<int> =
  (sexpr) => switch sexpr->getHeader {
    | None => None
    | Some(header) => switch header {
      | Atom(len) => Some(len)
      | _ => None
    }
  }

let getAtom: t => option<Uint8Array.t> =
  (sexpr) => switch sexpr->getHeader {
    | None => None
    | Some(header) => switch header {
      | Atom(size) => {
        let end = headerSize + size
        if sexpr->TypedArray.length <= end {
            Some(sexpr->TypedArray.subarray(
              ~start = headerSize,
              ~end = end
            ))
        } else {
          None
        }
      }
      | _ => None
    }
  }

let getCar: t => option<t> =
  (sexpr) => switch sexpr->getHeader {
    | None => None
    | Some(header) => switch header {
      | Cons(size) => Some(sexpr->TypedArray.subarray(
        ~start = headerSize,
        ~end = headerSize + size
      ))
      | _ => None
    }
  }

let getCdr: t => option<t> =
  (sexpr) => switch sexpr->getHeader {
    | None => None
    | Some(header) => switch header {
      | Cons(size) => Some(sexpr->TypedArray.subarray(
        ~start = headerSize + size,
      ))
      | _ => None
    }
  }

let getCarCdr: t => option<(t, t)> =
  (sexpr) => switch sexpr->getHeader {
    | None => None
    | Some(header) => switch header {
      | Cons(size) => {
        let cdrOffset = headerSize + size

        Some((
          sexpr->TypedArray.subarray(
            ~start = headerSize,
            ~end = cdrOffset
          ),
          sexpr->TypedArray.subarray(
            ~start = cdrOffset
          )
        ))
      }
      | _ => None
    }
  }

let forEach: (t, t => unit) => t =
  (sexpr, proc) => {
    let sexpr = ref(sexpr)
    let loop = ref(true)

    while loop.contents {
      switch sexpr.contents->getCarCdr {
        | None => {loop := false}
        | Some((car, cdr)) => {
          proc(car)
          sexpr := cdr
        }
      }
    }

    sexpr.contents
  }

