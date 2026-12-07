/// Which part of a page a translatable text belongs to.
///
/// The page's toggle menu offers each part its own switch: a reader
/// who wants the descriptions translated but not the comment section,
/// or the tag labels left in the original language while the body is
/// translated, flips the one switch that names it.
enum TranslationCategory { description, comment, label }
