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

open ChobitSexpr

@send external getI8Core: (DataView.t, int, bool) => int = "getInt8"
@send external setI8Core: (DataView.t, int, int, bool) => unit = "setInt8"
@send external getU8Core: (DataView.t, int, bool) => int = "getUint8"
@send external setU8Core: (DataView.t, int, int, bool) => unit = "setUint8"
@send external getI16Core: (DataView.t, int, bool) => int = "getInt16"
@send external setI16Core: (DataView.t, int, int, bool) => unit = "setInt16"
@send external getU16Core: (DataView.t, int, bool) => int = "getUint16"
@send external setU16Core: (DataView.t, int, int, bool) => unit = "setUint16"
@send external getI32Core: (DataView.t, int, bool) => int = "getInt32"
@send external setI32Core: (DataView.t, int, int, bool) => unit = "setInt32"
@send external getU32Core: (DataView.t, int, bool) => int = "getUint32"
@send external setU32Core: (DataView.t, int, int, bool) => unit = "setUint32"
@send external getI64Core: (DataView.t, int, bool) => bigint = "getBigInt64"
@send external setI64Core: (DataView.t, int, bigint, bool) => unit =
  "setBigInt64"
@send external getU64Core: (DataView.t, int, bool) => bigint = "getBigUint64"
@send external setU64Core: (DataView.t, int, bigint, bool) => unit =
  "setBigUint64"
@send external getF32Core: (DataView.t, int, bool) => float = "getFloat32"
@send external setF32Core: (DataView.t, int, float, bool) => unit = "setFloat32"
@send external getF64Core: (DataView.t, int, bool) => float = "getFloat64"
@send external setF64Core: (DataView.t, int, float, bool) => unit = "setFloat64"

let headerSize: int = 4

type t = DataView.t

let getDataView: ChobitSexpr.t => option<t> =
  (sexpr) => switch sexpr->ChobitSexpr.getHeader {
    | None => None
    | Some(header) => switch header {
      | Atom(size) => {
        if sexpr->toUint8Array->TypedArray.length <= (headerSize + size) {
          let offset =
              sexpr->toUint8Array->TypedArray.byteOffset + headerSize

          Some(DataView.fromBuffer(
            sexpr->toUint8Array->TypedArray.buffer,
            ~byteOffset = offset,
            ~length = size
          ))
        } else {
          None
        }
      }
      | _ => None
    }
  }

let byteSize: t => int = (view) => view->DataView.byteLength

let getI8: t => option<int> =
  (view) => if (view->DataView.byteLength) == 1 {
    Some(view->getI8Core(0, true))
  } else {
    None
  }
let setI8: (t, int) => bool =
  (view, val) => if (view->DataView.byteLength) == 1 {
    view->setI8Core(0, val, true)
    true
  } else {
    false
  }

let getU8: t => option<int> =
  (view) => if (view->DataView.byteLength) == 1 {
    Some(view->getU8Core(0, true))
  } else {
    None
  }
let setU8: (t, int) => bool =
  (view, val) => if (view->DataView.byteLength) == 1 {
    view->setU8Core(0, val, true)
    true
  } else {
    false
  }

let getI16: t => option<int> =
  (view) => if (view->DataView.byteLength) == 2 {
    Some(view->getI16Core(0, true))
  } else {
    None
  }
let setI16: (t, int) => bool =
  (view, val) => if (view->DataView.byteLength) == 2 {
    view->setI16Core(0, val, true)
    true
  } else {
    false
  }

let getU16: t => option<int> =
  (view) => if (view->DataView.byteLength) == 2 {
    Some(view->getU16Core(0, true))
  } else {
    None
  }
let setU16: (t, int) => bool =
  (view, val) => if (view->DataView.byteLength) == 2 {
    view->setU16Core(0, val, true)
    true
  } else {
    false
  }

let getI32: t => option<int> =
  (view) => if (view->DataView.byteLength) == 4 {
    Some(view->getI32Core(0, true))
  } else {
    None
  }
let setI32: (t, int) => bool =
  (view, val) => if (view->DataView.byteLength) == 4 {
    view->setI32Core(0, val, true)
    true
  } else {
    false
  }

let getU32: t => option<int> =
  (view) => if (view->DataView.byteLength) == 4 {
    Some(view->getU32Core(0, true))
  } else {
    None
  }
let setU32: (t, int) => bool =
  (view, val) => if (view->DataView.byteLength) == 4 {
    view->setU32Core(0, val, true)
    true
  } else {
    false
  }

let getI64: t => option<bigint> =
  (view) => if (view->DataView.byteLength) == 8 {
    Some(view->getI64Core(0, true))
  } else {
    None
  }
let setI64: (t, bigint) => bool =
  (view, val) => if (view->DataView.byteLength) == 8 {
    view->setI64Core(0, val, true)
    true
  } else {
    false
  }

let getU64: t => option<bigint> =
  (view) => if (view->DataView.byteLength) == 8 {
    Some(view->getU64Core(0, true))
  } else {
    None
  }
let setU64: (t, bigint) => bool =
  (view, val) => if (view->DataView.byteLength) == 8 {
    view->setU64Core(0, val, true)
    true
  } else {
    false
  }

let getF32: t => option<float> =
  (view) => if (view->DataView.byteLength) == 4 {
    Some(view->getF32Core(0, true))
  } else {
    None
  }
let setF32: (t, float) => bool =
  (view, val) => if (view->DataView.byteLength) == 4 {
    view->setF32Core(0, val, true)
    true
  } else {
    false
  }

let getF64: t => option<float> =
  (view) => if (view->DataView.byteLength) == 8 {
    Some(view->getF64Core(0, true))
  } else {
    None
  }
let setF64: (t, float) => bool =
  (view, val) => if (view->DataView.byteLength) == 8 {
    view->setF64Core(0, val, true)
    true
  } else {
    false
  }
