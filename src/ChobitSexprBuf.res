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

let headerSize: int = 4
let consFlag: int = 0x80_00_00_00
let notConsFlag: int = 0x7f_ff_ff_ff

@send external overwrite: (Uint8Array.t, Uint8Array.t, int) => unit = "set"
@send external setI8Core: (DataView.t, int, int, bool) => unit = "setInt8"
@send external setU8Core: (DataView.t, int, int, bool) => unit = "setUint8"
@send external setI16Core: (DataView.t, int, int, bool) => unit = "setInt16"
@send external setU16Core: (DataView.t, int, int, bool) => unit = "setUint16"
@send external setI32Core: (DataView.t, int, int, bool) => unit = "setInt32"
@send external setU32Core: (DataView.t, int, int, bool) => unit = "setUint32"
@send external setI64Core: (DataView.t, int, bigint, bool) => unit =
  "setBigInt64"
@send external setU64Core: (DataView.t, int, bigint, bool) => unit =
  "setBigUint64"
@send external setF32Core: (DataView.t, int, float, bool) => unit = "setFloat32"
@send external setF64Core: (DataView.t, int, float, bool) => unit = "setFloat64"

type rec t =
  | @as(0) Empty
  | @as(1) Completed(ChobitSexpr.t)
  | @as(2) Car
  | @as(3) Cdr(ChobitSexpr.t)
  | @as(4) List(array<ChobitSexpr.t>)

let createChobitSexprBuf: unit => t = () => Empty

let isEmpty: t => bool =
  (buf) => switch buf {
    | Empty => true
    | _ => false
  }

let isCompleted: t => bool =
  (buf) => switch buf {
    | Completed(_) => true
    | _ => false
  }

let isBuildingCar: t => bool =
  (buf) => switch buf {
    | Car => true
    | _ => false
  }

let isBuildingCdr: t => bool =
  (buf) => switch buf {
    | Cdr(_) => true
    | _ => false
  }

let isBuildingList: t => bool =
  (buf) => switch buf {
    | List(_) => true
    | _ => false
  }

let getSexpr: t => option<ChobitSexpr.t> =
  (buf) => switch buf {
    | Completed(sexpr) => Some(sexpr)
    | _ => None
  }

let setSexprHeaderToDataView: (DataView.t, sexprHeader) => unit =
  (view, header) => switch header {
    | Nil => view->setU32Core(0, 0, true)
    | Atom(size) => view->setU32Core(0, Int.bitwiseAnd(size, notConsFlag), true)
    | Cons(size) =>
      view->setU32Core(
          0,
          Int.bitwiseOr(Int.bitwiseAnd(size, notConsFlag), consFlag),
          true
      )
  }

let pushSexpr: (t, ChobitSexpr.t) => t =
  (buf, sexpr) => switch buf {
    | Empty => Completed(sexpr)
    | _ => buf
  }

let pushNil: t => t =
  (buf) => switch buf {
    | Empty => {
      let retBuf = ArrayBuffer.make(headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let view = DataView.fromBuffer(retBuf)

      view->setSexprHeaderToDataView(Nil)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let pushAtom: (t, Uint8Array.t) => t =
  (buf, ary) => switch buf {
    | Empty => {
      let len = ary->TypedArray.length

      let retBuf = ArrayBuffer.make(headerSize + len)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)

      let view = DataView.fromBuffer(
        retBuf,
        ~byteOffset = 0,
        ~length = headerSize
      )

      view->setSexprHeaderToDataView(header)
      ret->overwrite(ary, headerSize)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let buildCons: t => t =
  (buf) => switch buf {
    | Empty => Car
    | _ => buf
  }

let pushCar: (t, ChobitSexpr.t) => t =
  (buf, sexpr) => switch buf {
    | Car => Cdr(sexpr)
    | _ => buf
  }

let pushCdr: (t, ChobitSexpr.t) => t =
  (buf, sexpr) => switch buf {
    | Cdr(car) => {
      let carLen = car->toUint8Array->TypedArray.length
      let cdrLen = sexpr->toUint8Array->TypedArray.length

      let retBuf = ArrayBuffer.make(headerSize + carLen + cdrLen)
      let ret = Uint8Array.fromBuffer(retBuf)

      let headerOffset = 0
      let carOffset = headerOffset + headerSize
      let cdrOffset = carOffset + carLen
      let cdrEnd = cdrOffset + cdrLen

      let headerPart = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerOffset,
        ~length = headerSize
      )

      let carPart = ret->TypedArray.subarray(
        ~start = carOffset,
        ~end = cdrOffset
      )

      let cdrPart = ret->TypedArray.subarray(
        ~start = cdrOffset,
        ~end = cdrEnd
      )

      headerPart->setSexprHeaderToDataView(Cons(carLen))
      carPart->overwrite(car->toUint8Array, 0)
      cdrPart->overwrite(sexpr->toUint8Array, 0)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let buildList: t => t =
  (buf) => switch buf {
    | Empty => List([])
    | _ => buf
  }

let pushItem: (t, ChobitSexpr.t) => t =
  (buf, sexpr) => switch buf {
    | List(sexprAry) => {
      sexprAry->Array.push(sexpr)
      List(sexprAry)
    }

    | _ => buf
  }

let finishList: (t, ~lastSexpr: ChobitSexpr.t=?) => t =
  (buf, ~lastSexpr: option<ChobitSexpr.t>=?) => switch buf {
    | List(sexprAry) => {
      let len = ref(0)

      sexprAry->Array.forEach(
        (sexpr) => {
          len := len.contents +
              headerSize +
              sexpr->toUint8Array->TypedArray.length
        }
      )

      let len = len.contents + switch lastSexpr {
        | Some(sexpr) => sexpr->toUint8Array->TypedArray.length
        | None => headerSize
      }

      let retBuf = ArrayBuffer.make(len)
      let ret = Uint8Array.fromBuffer(retBuf)

      let offset = ref(ret->TypedArray.byteOffset)

      sexprAry->Array.forEach(
        (sexpr) => {
          let sexprLen = sexpr->toUint8Array->TypedArray.length

          let headerPart = DataView.fromBuffer(
            retBuf,
            ~byteOffset = offset.contents,
            ~length = headerSize
          )

          let carPart = Uint8Array.fromBuffer(
            retBuf,
            ~byteOffset = offset.contents + headerSize,
            ~length = sexprLen
          )

          headerPart->setSexprHeaderToDataView(Cons(sexprLen))
          carPart->overwrite(sexpr->toUint8Array, 0)

          offset := offset.contents + headerSize + sexprLen
        }
      )

      switch lastSexpr {
        | Some(last) => {
          let lastLen = last->toUint8Array->TypedArray.length

          let cdrPart = Uint8Array.fromBuffer(
            retBuf,
            ~byteOffset = offset.contents,
            ~length = lastLen
          )

          cdrPart->overwrite(last->toUint8Array, 0)

          Completed(ret->fromUint8Array)
        }

        | None => {
          let headerPart = DataView.fromBuffer(
            retBuf,
            ~byteOffset = offset.contents,
            ~length = headerSize
          )

          headerPart->setSexprHeaderToDataView(Nil)

          Completed(ret->fromUint8Array)
        }
      }
    }

    | _ => buf
  }

let pushI8: (t, int) => t =
  (buf, num) => switch buf {
    | Empty => {
      let len = 1

      let retBuf = ArrayBuffer.make(len + headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)
      let headerView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = ret->TypedArray.byteOffset,
        ~length = headerSize
      )

      let payloadView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerSize
      )

      headerView->setSexprHeaderToDataView(header)
      payloadView->setI8Core(0, num, true)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let pushU8: (t, int) => t =
  (buf, num) => switch buf {
    | Empty => {
      let len = 1

      let retBuf = ArrayBuffer.make(len + headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)
      let headerView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = ret->TypedArray.byteOffset,
        ~length = headerSize
      )

      let payloadView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerSize
      )

      headerView->setSexprHeaderToDataView(header)
      payloadView->setU8Core(0, num, true)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let pushI16: (t, int) => t =
  (buf, num) => switch buf {
    | Empty => {
      let len = 2

      let retBuf = ArrayBuffer.make(len + headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)
      let headerView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = ret->TypedArray.byteOffset,
        ~length = headerSize
      )

      let payloadView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerSize
      )

      headerView->setSexprHeaderToDataView(header)
      payloadView->setI16Core(0, num, true)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let pushU16: (t, int) => t =
  (buf, num) => switch buf {
    | Empty => {
      let len = 2

      let retBuf = ArrayBuffer.make(len + headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)
      let headerView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = ret->TypedArray.byteOffset,
        ~length = headerSize
      )

      let payloadView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerSize
      )

      headerView->setSexprHeaderToDataView(header)
      payloadView->setU16Core(0, num, true)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let pushI32: (t, int) => t =
  (buf, num) => switch buf {
    | Empty => {
      let len = 4

      let retBuf = ArrayBuffer.make(len + headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)
      let headerView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = ret->TypedArray.byteOffset,
        ~length = headerSize
      )

      let payloadView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerSize
      )

      headerView->setSexprHeaderToDataView(header)
      payloadView->setI32Core(0, num, true)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let pushU32: (t, int) => t =
  (buf, num) => switch buf {
    | Empty => {
      let len = 4

      let retBuf = ArrayBuffer.make(len + headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)
      let headerView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = ret->TypedArray.byteOffset,
        ~length = headerSize
      )

      let payloadView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerSize
      )

      headerView->setSexprHeaderToDataView(header)
      payloadView->setU32Core(0, num, true)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let pushI64: (t, bigint) => t =
  (buf, num) => switch buf {
    | Empty => {
      let len = 8

      let retBuf = ArrayBuffer.make(len + headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)
      let headerView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = ret->TypedArray.byteOffset,
        ~length = headerSize
      )

      let payloadView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerSize
      )

      headerView->setSexprHeaderToDataView(header)
      payloadView->setI64Core(0, num, true)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let pushU64: (t, bigint) => t =
  (buf, num) => switch buf {
    | Empty => {
      let len = 8

      let retBuf = ArrayBuffer.make(len + headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)
      let headerView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = ret->TypedArray.byteOffset,
        ~length = headerSize
      )

      let payloadView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerSize
      )

      headerView->setSexprHeaderToDataView(header)
      payloadView->setU64Core(0, num, true)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let pushF32: (t, float) => t =
  (buf, num) => switch buf {
    | Empty => {
      let len = 4

      let retBuf = ArrayBuffer.make(len + headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)
      let headerView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = ret->TypedArray.byteOffset,
        ~length = headerSize
      )

      let payloadView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerSize
      )

      headerView->setSexprHeaderToDataView(header)
      payloadView->setF32Core(0, num, true)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }

let pushF64: (t, float) => t =
  (buf, num) => switch buf {
    | Empty => {
      let len = 8

      let retBuf = ArrayBuffer.make(len + headerSize)
      let ret = Uint8Array.fromBuffer(retBuf)

      let header = Atom(len)
      let headerView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = ret->TypedArray.byteOffset,
        ~length = headerSize
      )

      let payloadView = DataView.fromBuffer(
        retBuf,
        ~byteOffset = headerSize
      )

      headerView->setSexprHeaderToDataView(header)
      payloadView->setF64Core(0, num, true)

      Completed(ret->fromUint8Array)
    }

    | _ => buf
  }
