//===----------------------------------------------------------------------===//
//
// This source file is part of the Swift Binary Parsing open source project
//
// Copyright (c) 2025 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
//
// See https://swift.org/LICENSE.txt for license information
//
//===----------------------------------------------------------------------===//

import BinaryParsingMacros
import MacroTesting
import Testing

@Suite(
  .macros(macros: ["magicNumber": MagicNumberStringMacro.self])
)
struct StringifyMacroSwiftTestingTests {
  @Test
  func magicNumberString() {
    assertMacro {
      #"try #magicNumber("qoif", parsing: &data)"#
    } expansion: {
      "try _loadAndCheckDirectBytes(parsing: &data, bigEndianValue: 0x716f6966 as UInt32)"
    }
  }

  @Test
  func magicNumberStringWithEscapes() {
    assertMacro {
      #"try #magicNumber("BT\0\0", parsing: &data)"#
    } expansion: {
      "try _loadAndCheckDirectBytes(parsing: &data, bigEndianValue: 0x42540000 as UInt32)"
    }
  }

  @Test
  func magicNumberStringWithNonASCIIEscape() {
    assertMacro {
      #"try #magicNumber("\u{E9}A", parsing: &data)"#
    } diagnostics: {
      #"""
      try #magicNumber("\u{E9}A", parsing: &data)
          ┬──────────────────────────────────────
          ╰─ 🛑 Magic number must be ASCII only.
      """#
    }
  }

  @Test
  func magicNumberRawStringWithEscapes() {
    assertMacro {
      ##"try #magicNumber(#"BT\#0\#0"#, parsing: &data)"##
    } expansion: {
      "try _loadAndCheckDirectBytes(parsing: &data, bigEndianValue: 0x42540000 as UInt32)"
    }
  }

  @Test
  func magicNumberStringOfEscapesOnly() {
    assertMacro {
      #"try #magicNumber("\0\0", parsing: &data)"#
    } expansion: {
      "try _loadAndCheckDirectBytes(parsing: &data, bigEndianValue: 0x0 as UInt16)"
    }
  }
}
