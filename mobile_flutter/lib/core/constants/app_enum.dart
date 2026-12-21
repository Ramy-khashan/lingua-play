enum RouterType { goName, pushName, relacementName, pushReplacementNamed }

enum RequestStatus { init, loading, success, failed }

/// How captions show under a video.
enum SubtitleMode { target, targetAndArabic, hidden }

/// Page colour for the book reader. Values follow common comfortable-reading
/// guidance: warm off-white paper by day, sepia to cut blue light, and a dim
/// low-contrast night page (no pure black/white glare). [auto] follows the
/// app: paper by day, night in dark mode. New values go last (stored index).
enum ReaderTheme { paper, sepia, night, auto }
