// packages/sqlite_viewer/test/src/utils/query_validator_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite_viewer/src/failures/sqlite_viewer_failure.dart';
import 'package:sqlite_viewer/src/utils/query_validator.dart';

void main() {
  group('QueryValidator.validate', () {
    test('returns Right with trimmed sql for SELECT', () {
      final result = QueryValidator.validate('  SELECT * FROM users  ');
      expect(result.isRight(), isTrue);
      expect(
        result.match((_) => '', (s) => s),
        'SELECT * FROM users',
      );
    });

    test('returns Right for lowercase select', () {
      final result = QueryValidator.validate('select * from users');
      expect(result.isRight(), isTrue);
    });

    test('returns Right for WITH (CTE) statements', () {
      final result = QueryValidator.validate(
        'WITH cte AS (SELECT 1) SELECT * FROM cte',
      );
      expect(result.isRight(), isTrue);
    });

    test('returns Right for lowercase with', () {
      final result = QueryValidator.validate('with cte AS (SELECT 1) SELECT 1');
      expect(result.isRight(), isTrue);
    });

    test('returns Left with empty-query reason for empty string', () {
      final result = QueryValidator.validate('');
      expect(result.isLeft(), isTrue);
      result.match(
        (f) {
          expect(f, isA<ViewerInvalidQuery>());
          expect(f.message, 'Query cannot be empty');
        },
        (_) => fail('expected Left'),
      );
    });

    test('returns Left for whitespace-only input', () {
      final result = QueryValidator.validate('   \n\t  ');
      expect(result.isLeft(), isTrue);
      result.match(
        (f) => expect(f.message, 'Query cannot be empty'),
        (_) => fail('expected Left'),
      );
    });

    test('returns Left when semicolon is present', () {
      final result = QueryValidator.validate('SELECT 1; DROP TABLE users');
      expect(result.isLeft(), isTrue);
      result.match(
        (f) {
          expect(f, isA<ViewerInvalidQuery>());
          expect(
            f.message,
            'Multiple statements not allowed (semicolon detected)',
          );
        },
        (_) => fail('expected Left'),
      );
    });

    test('returns Left when trailing semicolon present', () {
      final result = QueryValidator.validate('SELECT 1;');
      expect(result.isLeft(), isTrue);
    });

    test('returns Left for DROP TABLE', () {
      final result = QueryValidator.validate('DROP TABLE users');
      expect(result.isLeft(), isTrue);
      result.match(
        (f) => expect(
          f.message,
          'Only SELECT and WITH statements are allowed',
        ),
        (_) => fail('expected Left'),
      );
    });

    test('returns Left for EXPLAIN', () {
      final result = QueryValidator.validate('EXPLAIN SELECT * FROM users');
      expect(result.isLeft(), isTrue);
    });

    test('returns Left for PRAGMA', () {
      final result = QueryValidator.validate('PRAGMA table_info(users)');
      expect(result.isLeft(), isTrue);
    });

    test('returns Left for INSERT', () {
      final result = QueryValidator.validate('INSERT INTO users VALUES (1)');
      expect(result.isLeft(), isTrue);
    });

    test('returns Left for UPDATE', () {
      final result = QueryValidator.validate("UPDATE users SET name = 'x'");
      expect(result.isLeft(), isTrue);
    });

    test('returns Left for DELETE', () {
      final result = QueryValidator.validate('DELETE FROM users');
      expect(result.isLeft(), isTrue);
    });

    test('preserves trimmed query in failure when not SELECT/WITH', () {
      final result = QueryValidator.validate('  DROP TABLE users  ');
      result.match(
        (f) {
          expect(f, isA<ViewerInvalidQuery>());
          expect((f as ViewerInvalidQuery).query, 'DROP TABLE users');
        },
        (_) => fail('expected Left'),
      );
    });

    test('preserves trimmed query in failure when semicolon present', () {
      final result = QueryValidator.validate('  SELECT 1; SELECT 2  ');
      result.match(
        (f) {
          expect(f, isA<ViewerInvalidQuery>());
          expect((f as ViewerInvalidQuery).query, 'SELECT 1; SELECT 2');
        },
        (_) => fail('expected Left'),
      );
    });
  });

  group('QueryValidator.validate statement after WITH', () {
    const withReason = 'A WITH clause must be followed by a SELECT statement';

    void expectRejected(String sql, {String reason = withReason}) {
      final result = QueryValidator.validate(sql);
      expect(result.isLeft(), isTrue, reason: 'accepted: $sql');
      result.match(
        (f) {
          expect(f, isA<ViewerInvalidQuery>());
          expect(f.message, reason);
          expect((f as ViewerInvalidQuery).query, sql.trim());
        },
        (_) => fail('expected Left'),
      );
    }

    void expectAccepted(String sql) {
      final result = QueryValidator.validate(sql);
      expect(result.isRight(), isTrue, reason: 'rejected: $sql');
      expect(result.match((_) => '', (s) => s), sql.trim());
    }

    // Regression: only the SELECT/WITH prefix used to be checked, so these
    // data-modifying statements passed as read-only.
    test('rejects WITH ... DELETE', () {
      expectRejected('WITH x AS (SELECT 1) DELETE FROM t');
    });

    test('rejects WITH ... INSERT', () {
      expectRejected('with x as (select 1) insert into t select * from x');
    });

    test('rejects WITH ... UPDATE', () {
      expectRejected('WITH x AS (SELECT 1) UPDATE t SET a = 1');
    });

    test('rejects WITH ... REPLACE', () {
      expectRejected('WITH x AS (SELECT 1) REPLACE INTO t VALUES (1)');
    });

    test('rejects a write after several common table expressions', () {
      expectRejected('WITH a AS (SELECT 1), b AS (SELECT 2) DELETE FROM t');
    });

    test('rejects a write after a CTE with a column list', () {
      expectRejected('WITH x(a, b) AS (SELECT 1, 2) DELETE FROM t');
    });

    test('rejects a WITH clause that has no statement after it', () {
      expectRejected('WITH x AS (SELECT 1)');
      expectRejected('WITH');
      expectRejected('WITH x AS (SELECT 1');
      expectRejected('WITH x AS (SELECT 1)) SELECT 1');
    });

    test('accepts a recursive CTE with a column list', () {
      expectAccepted(
        'WITH RECURSIVE c(n) AS ('
        'SELECT 1 UNION ALL SELECT n + 1 FROM c WHERE n < 5'
        ') SELECT n FROM c',
      );
    });

    test('accepts several CTEs, materialization hints and nesting', () {
      expectAccepted(
        'WITH a AS (SELECT 1), '
        'b(x, y) AS NOT MATERIALIZED (SELECT 1, (2 + (3))) '
        'SELECT 1e5, (SELECT 2) FROM a, b',
      );
    });

    test('accepts identifiers with non-ASCII characters', () {
      expectAccepted('WITH été AS (SELECT 1) SELECT * FROM été');
    });

    test('does not split a non-ASCII word into a SELECT keyword', () {
      expectRejected('WITH x AS (SELECT 1) éSELECT 1');
    });

    group('ignores a decoy SELECT hidden in', () {
      test('a block comment', () {
        expectRejected('WITH x AS (SELECT 1) /* ) SELECT */ DELETE FROM t');
      });

      test('a line comment', () {
        expectRejected('WITH x AS (SELECT 1) -- ) SELECT\nDELETE FROM t');
      });

      test('a string literal', () {
        expectRejected("WITH x AS (SELECT ') SELECT' ) DELETE FROM t");
      });

      test('a string literal with an escaped quote', () {
        expectRejected("WITH x AS (SELECT 'it''s ) SELECT') DELETE FROM t");
      });

      test('a double-quoted identifier', () {
        expectRejected('WITH "a) SELECT" AS (SELECT 1) DELETE FROM t');
      });

      test('a double-quoted identifier with an escaped quote', () {
        expectRejected('WITH "a"") SELECT" AS (SELECT 1) DELETE FROM t');
      });

      test('a backtick-quoted identifier', () {
        expectRejected('WITH `a) SELECT` AS (SELECT 1) DELETE FROM t');
      });

      test('a bracketed identifier', () {
        expectRejected('WITH [a) SELECT] AS (SELECT 1) DELETE FROM t');
      });

      test('an unterminated string literal', () {
        expectRejected("WITH x AS (SELECT 1) ') SELECT");
      });

      test('an unterminated line comment', () {
        expectRejected('WITH x AS (SELECT 1) -- ) SELECT');
      });
    });
  });

  group('QueryValidator.validate keywords', () {
    const startReason = 'Only SELECT and WITH statements are allowed';

    String? reasonFor(String sql) =>
        QueryValidator.validate(sql).match((f) => f.message, (_) => null);

    test('does not flag write keywords used as functions or text', () {
      expect(
        reasonFor("SELECT replace(name, 'a', 'b') FROM users"),
        isNull,
      );
      expect(reasonFor("SELECT 'DELETE FROM users'"), isNull);
      expect(reasonFor('SELECT "update" FROM users'), isNull);
    });

    test('accepts SELECT directly followed by a symbol', () {
      expect(reasonFor('select*from users'), isNull);
    });

    test('accepts a query that starts with a comment', () {
      expect(reasonFor('/* note */ SELECT 1'), isNull);
      expect(reasonFor('-- note\nSELECT 1'), isNull);
    });

    test('requires SELECT or WITH as a whole word', () {
      expect(reasonFor('SELECTED FROM users'), startReason);
      expect(reasonFor('WITHDRAW 1'), startReason);
    });

    test('rejects a query with no top-level keyword', () {
      expect(reasonFor('(SELECT 1)'), startReason);
      expect(reasonFor("'SELECT 1'"), startReason);
      expect(reasonFor('/* SELECT 1'), startReason);
    });
  });

  group('QueryValidator.isValid', () {
    test('returns true for SELECT', () {
      expect(QueryValidator.isValid('SELECT * FROM users'), isTrue);
    });

    test('returns true for WITH', () {
      expect(
        QueryValidator.isValid('WITH cte AS (SELECT 1) SELECT * FROM cte'),
        isTrue,
      );
    });

    test('returns false for empty', () {
      expect(QueryValidator.isValid(''), isFalse);
    });

    test('returns false for DROP', () {
      expect(QueryValidator.isValid('DROP TABLE users'), isFalse);
    });

    test('returns false for a write behind a WITH clause', () {
      expect(
        QueryValidator.isValid('WITH x AS (SELECT 1) DELETE FROM t'),
        isFalse,
      );
    });

    test('returns false for query with semicolon', () {
      expect(QueryValidator.isValid('SELECT 1; SELECT 2'), isFalse);
    });
  });
}
