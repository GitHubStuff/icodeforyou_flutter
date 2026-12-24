// packages/sqlite_viewer/lib/src/utils/query_validator.dart

import 'package:fpdart/fpdart.dart';

import 'package:sqlite_viewer/src/failures/sqlite_viewer_failure.dart';

const String _select = 'SELECT';
const String _with = 'WITH';
const String _as = 'AS';
const String _closeParen = ')';
const String _comma = ',';

/// Validates SQL queries for sqlite_viewer.
///
/// Only read-only statements are allowed: a SELECT, or a WITH (Common Table
/// Expression) clause whose main statement is a SELECT.
/// Rejects EXPLAIN, PRAGMA, and any data-modifying statements, including
/// the ones SQLite accepts after a WITH clause (INSERT, REPLACE, UPDATE and
/// DELETE).
abstract final class QueryValidator {
  /// Validates that [sql] is a safe read-only query.
  ///
  /// Returns [Right] with the trimmed query if valid.
  /// Returns [Left] with [ViewerInvalidQuery] if invalid.
  ///
  /// Validation rules:
  /// - Must not be empty
  /// - Must not contain semicolons (prevents SQL injection)
  /// - The first keyword must be SELECT or WITH (case-insensitive)
  /// - The statement that follows a WITH clause must be a SELECT
  ///
  /// Keywords are read from the statement itself: text inside comments,
  /// string literals and quoted identifiers is never mistaken for one.
  ///
  /// Examples:
  /// ```dart
  /// validate('SELECT * FROM users');           // Right('SELECT * FROM users')
  /// validate('  select * from users  ');       // Right('select * from users')
  /// validate('WITH cte AS (...) SELECT ...');  // Right(...)
  /// validate('WITH cte AS (...) DELETE ...');  // Left(ViewerInvalidQuery)
  /// validate('DROP TABLE users');              // Left(ViewerInvalidQuery)
  /// validate('SELECT *; DROP TABLE users');    // Left(ViewerInvalidQuery)
  /// validate('EXPLAIN SELECT * FROM users');   // Left(ViewerInvalidQuery)
  /// validate('PRAGMA table_info(users)');      // Left(ViewerInvalidQuery)
  /// ```
  static Either<SqliteViewerFailure, String> validate(String sql) {
    final trimmed = sql.trim();

    // Check for empty query
    if (trimmed.isEmpty) {
      return const Left(
        ViewerInvalidQuery('', 'Query cannot be empty'),
      );
    }

    // Check for SQL injection (multiple statements)
    if (trimmed.contains(';')) {
      return Left(
        ViewerInvalidQuery(
          trimmed,
          'Multiple statements not allowed (semicolon detected)',
        ),
      );
    }

    final tokens = _TopLevelScanner(trimmed).scan();
    final firstKeyword = tokens.firstOrNull;

    // Check for valid starting keywords
    if (firstKeyword != _select && firstKeyword != _with) {
      return Left(
        ViewerInvalidQuery(
          trimmed,
          'Only SELECT and WITH statements are allowed',
        ),
      );
    }

    // SQLite also accepts INSERT, REPLACE, UPDATE and DELETE after a WITH
    // clause, so the prefix alone does not make the statement read-only.
    if (firstKeyword == _with && _statementAfterWith(tokens) != _select) {
      return Left(
        ViewerInvalidQuery(
          trimmed,
          'A WITH clause must be followed by a SELECT statement',
        ),
      );
    }

    return Right(trimmed);
  }

  /// Returns the keyword of the statement a WITH clause belongs to, or
  /// `null` when the clause is not followed by one.
  ///
  /// Every common table expression ends in a parenthesised SELECT, and so
  /// does its optional column list. Outside parentheses a closing one is
  /// therefore followed by `AS` (after a column list), by a comma (before
  /// the next expression), or by the main statement.
  static String? _statementAfterWith(List<String> topLevelTokens) {
    for (var index = 1; index < topLevelTokens.length; index++) {
      final token = topLevelTokens[index];
      final followsGroup = topLevelTokens[index - 1] == _closeParen;
      final isSeparator =
          token == _as || token == _comma || token == _closeParen;
      if (followsGroup && !isSeparator) return token;
    }
    return null;
  }

  /// Quick check if a query is valid without returning Either.
  ///
  /// Useful for UI validation before submission.
  static bool isValid(String sql) {
    return validate(sql).isRight();
  }
}

/// Reads the tokens of a SQL statement that sit outside all parentheses.
///
/// The result holds, in source order:
/// * every bare word, upper-cased (keywords and unquoted identifiers);
/// * `)` for each parenthesised group that closes back to the top level;
/// * `,` for each top-level comma.
///
/// Comments, string literals, quoted identifiers, numbers and everything
/// inside parentheses are skipped, following SQLite's own lexical rules.
final class _TopLevelScanner {
  _TopLevelScanner(this._sql);

  /// Opening quote characters mapped to the character that closes them.
  static const Map<String, String> _quoteClosers = {
    "'": "'",
    '"': '"',
    '`': '`',
    '[': ']',
  };

  static const String _lineComment = '--';
  static const String _blockCommentOpen = '/*';
  static const String _blockCommentClose = '*/';

  static final int _lowerA = 'a'.codeUnitAt(0);
  static final int _lowerZ = 'z'.codeUnitAt(0);
  static final int _upperA = 'A'.codeUnitAt(0);
  static final int _upperZ = 'Z'.codeUnitAt(0);
  static final int _zero = '0'.codeUnitAt(0);
  static final int _nine = '9'.codeUnitAt(0);
  static final int _underscore = '_'.codeUnitAt(0);
  static final int _dollar = r'$'.codeUnitAt(0);

  /// SQLite treats every non-ASCII character as part of an identifier.
  static const int _firstNonAscii = 0x80;

  final String _sql;
  final List<String> _tokens = [];
  int _position = 0;
  int _depth = 0;

  /// Scans the whole statement and returns its top-level tokens.
  List<String> scan() {
    while (_position < _sql.length) {
      final char = _sql[_position];
      if (_sql.startsWith(_lineComment, _position)) {
        _skipPast('\n', from: _position + _lineComment.length);
      } else if (_sql.startsWith(_blockCommentOpen, _position)) {
        _skipPast(
          _blockCommentClose,
          from: _position + _blockCommentOpen.length,
        );
      } else if (_quoteClosers[char] case final closer?) {
        _skipQuoted(closer);
      } else if (_isWordChar(_sql.codeUnitAt(_position))) {
        _readWord();
      } else {
        _readSymbol(char);
      }
    }
    return _tokens;
  }

  /// Moves just past the next [terminator] found at or after [from], or to
  /// the end of the statement when there is none.
  void _skipPast(String terminator, {required int from}) {
    final index = _sql.indexOf(terminator, from);
    _position = index < 0 ? _sql.length : index + terminator.length;
  }

  /// Moves past a quoted literal or identifier that ends with [closer].
  ///
  /// A doubled closing quote is an escaped quote, not the end. Bracketed
  /// identifiers have no escape.
  void _skipQuoted(String closer) {
    final canEscape = closer != ']';
    var searchFrom = _position + 1;
    while (true) {
      final index = _sql.indexOf(closer, searchFrom);
      if (index < 0) {
        _position = _sql.length;
        return;
      }
      if (canEscape && _sql.startsWith(closer, index + 1)) {
        searchFrom = index + 2;
        continue;
      }
      _position = index + 1;
      return;
    }
  }

  /// Reads a run of word characters. It is a token only at the top level,
  /// and only when it is not a number.
  void _readWord() {
    final start = _position;
    while (_position < _sql.length && _isWordChar(_sql.codeUnitAt(_position))) {
      _position++;
    }
    if (_depth == 0 && !_isDigit(_sql.codeUnitAt(start))) {
      _tokens.add(_sql.substring(start, _position).toUpperCase());
    }
  }

  /// Tracks parenthesis depth and records top-level separators.
  void _readSymbol(String char) {
    if (char == '(') {
      _depth++;
    } else if (char == _closeParen) {
      _depth--;
      if (_depth == 0) _tokens.add(_closeParen);
    } else if (char == _comma && _depth == 0) {
      _tokens.add(_comma);
    }
    _position++;
  }

  static bool _isDigit(int codeUnit) => codeUnit >= _zero && codeUnit <= _nine;

  static bool _isWordChar(int codeUnit) =>
      (codeUnit >= _lowerA && codeUnit <= _lowerZ) ||
      (codeUnit >= _upperA && codeUnit <= _upperZ) ||
      _isDigit(codeUnit) ||
      codeUnit == _underscore ||
      codeUnit == _dollar ||
      codeUnit >= _firstNonAscii;
}
