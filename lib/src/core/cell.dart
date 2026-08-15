import 'package:xterm/src/utils/hash_values.dart';

class CellData {
  CellData({
    required this.foreground,
    required this.background,
    required this.flags,
    required this.content,
  });

  factory CellData.empty() {
    return CellData(
      foreground: 0,
      background: 0,
      flags: 0,
      content: 0,
    );
  }

  int foreground;

  int background;

  int flags;

  int content;

  int getHash() {
    // Mask off the hyperlink id (the free high bits — see CellLink) so a link never fragments the
    // glyph cache: it doesn't change how the cell is drawn. This hash is used only as the paint-cache
    // key (painter.dart).
    return hashValues(foreground, background, flags & CellAttr.mask, content);
  }

  @override
  String toString() {
    return 'CellData{foreground: $foreground, background: $background, flags: $flags, content: $content}';
  }
}

abstract class CellAttr {
  static const bold = 1 << 0;
  static const faint = 1 << 1;
  static const italic = 1 << 2;
  static const underline = 1 << 3;
  static const blink = 1 << 4;
  static const inverse = 1 << 5;
  static const invisible = 1 << 6;
  static const strikethrough = 1 << 7;

  /// The rendered attribute bits (0-7). The free high bits above carry an OSC 8 hyperlink id (see
  /// [CellLink]); [CellData.getHash] masks them out so a link never fragments the glyph cache.
  static const mask = 0xFF;
}

abstract class CellColor {
  static const valueMask = 0xFFFFFF;

  static const typeShift = 25;
  static const typeMask = 3 << typeShift;

  static const normal = 0 << typeShift;
  static const named = 1 << typeShift;
  static const palette = 2 << typeShift;
  static const rgb = 3 << typeShift;
}

abstract class CellContent {
  static const codepointMask = 0x1fffff;

  static const widthShift = 22;
  // static const widthMask = 3 << widthShift;
}

/// An OSC 8 hyperlink id, stashed in the free high bits of the attribute cell above the [CellAttr]
/// flags (bits 0-7). The id indexes the terminal's link registry (id → URI); 0 means no link. Reflow
/// bulk-copies the whole attribute int, so the id survives re-wrap with no extra bookkeeping.
abstract class CellLink {
  static const shift = 8;
}
