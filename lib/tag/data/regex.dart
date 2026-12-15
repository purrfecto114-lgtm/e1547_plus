RegExp poolRegex() => RegExp(r'^pool:(?<id>\d+)$');

// The username a host reports is foreign input: unescaped, its
// regex metacharacters either throw while the label builds or build a
// pattern that chokes on long history tags.
RegExp favRegex(String username) =>
    RegExp(r'^fav:' + RegExp.escape(username) + r'$');
