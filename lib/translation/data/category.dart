/// Which part of a page a translatable text belongs to.
///
/// The page's toggle menu offers each part its own switch: a reader
/// who wants the descriptions translated but not the comment section,
/// or the tag labels left in the original language while the body is
/// translated, flips the one switch that names it. The settings carry
/// a default for each part, so the choice a reader made once follows
/// every page before any page's own override takes over.
enum TranslationCategory { description, comment, label }

/// Answers whether the texts of [category] translate by default —
/// the settings' own verdict, which the pages consult under the
/// global switch.
typedef TranslationCategoryLookup = bool Function(TranslationCategory category);
