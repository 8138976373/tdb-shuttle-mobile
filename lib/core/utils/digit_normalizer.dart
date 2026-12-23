/// Converts Malayalam (`൦–൯`), Arabic-Indic (`٠–٩`), Extended Arabic-Indic
/// (`۰–۹`), and Devanagari (`०–९`) numerals into standard ASCII digits (`0–9`).
abstract final class DigitNormalizer {
  static String normalize(String input) {
    if (input.isEmpty) {
      return input;
    }
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= 0x0D66 && rune <= 0x0D6F) {
        // Malayalam digits
        buffer.writeCharCode(0x30 + (rune - 0x0D66));
      } else if (rune >= 0x0660 && rune <= 0x0669) {
        // Arabic-Indic digits
        buffer.writeCharCode(0x30 + (rune - 0x0660));
      } else if (rune >= 0x06F0 && rune <= 0x06F9) {
        // Extended Arabic-Indic digits
        buffer.writeCharCode(0x30 + (rune - 0x06F0));
      } else if (rune >= 0x0966 && rune <= 0x096F) {
        // Devanagari (Hindi) digits
        buffer.writeCharCode(0x30 + (rune - 0x0966));
      } else {
        buffer.writeCharCode(rune);
      }
    }
    return buffer.toString();
  }
}
