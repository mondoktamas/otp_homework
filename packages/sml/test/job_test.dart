import 'dart:async';

import 'package:sml/sml.dart';
import 'package:test/test.dart';

void main() {
  group('currentJob', () {
    test('is null outside of a job', () {
      expect(currentJob, isNull);
    });

    test('is the running job inside run', () {
      final job = Job('load');
      expect(job.run(() => currentJob), same(job));
    });

    test('survives await gaps', () async {
      final job = Job('load');
      final seen = <Job?>[];
      await job.run(() async {
        seen.add(currentJob);
        await Future<void>.delayed(Duration.zero);
        seen.add(currentJob);
        await Future<void>.value();
        seen.add(currentJob);
      });
      expect(seen, [same(job), same(job), same(job)]);
      expect(currentJob, isNull);
    });

    test('nested jobs shadow the outer job and restore it', () {
      final outer = Job('outer');
      final inner = Job('inner');
      final seen = outer.run(
        () => [currentJob, inner.run(() => currentJob), currentJob],
      );
      expect(seen, [same(outer), same(inner), same(outer)]);
    });

    test('stream callbacks keep the job they were listened in', () async {
      final job = Job('feed');
      final controller = StreamController<int>();
      final seen = <Job?>[];
      job.run(() => controller.stream.listen((_) => seen.add(currentJob)));
      controller.add(1);
      await Future<void>.delayed(Duration.zero);
      expect(seen, [same(job)]);
      await controller.close();
    });
  });

  group('Job', () {
    test('exposes its name and argument', () {
      final job = Job('search', argument: 'abc');
      expect(job.name, 'search');
      expect(job.argument, 'abc');
    });

    test('label includes the argument only when present', () {
      expect(Job('load').label, 'load');
      expect(Job('search', argument: 'abc').label, 'search(abc)');
      expect(Job('page', argument: 0).label, 'page(0)');
    });

    test('starts active', () {
      final job = Job('load');
      expect(job.isActive, isTrue);
      expect(job.isCancelled, isFalse);
      expect(job.ensureActive, returnsNormally);
    });

    test('cancel flips the flags', () {
      final job = Job('load')..cancel();
      expect(job.isActive, isFalse);
      expect(job.isCancelled, isTrue);
    });

    test('ensureActive throws once cancelled', () {
      final job = Job('search', argument: 'abc')..cancel();
      expect(
        job.ensureActive,
        throwsA(
          isA<JobCancelledException>().having(
            (error) => error.jobName,
            'jobName',
            'search(abc)',
          ),
        ),
      );
    });

    test('cancel runs handlers once, in registration order', () {
      final job = Job('load');
      final calls = <String>[];
      job
        ..onCancel(() => calls.add('first'))
        ..onCancel(() => calls.add('second'))
        ..cancel()
        ..cancel();
      expect(calls, ['first', 'second']);
    });

    test('onCancel runs immediately when already cancelled', () {
      final job = Job('load')..cancel();
      var called = 0;
      job.onCancel(() => called++);
      expect(called, 1);
    });

    test('handlers are not run without cancel', () {
      var called = 0;
      Job('load').onCancel(() => called++);
      expect(called, 0);
    });

    test('a failing handler does not stop the others', () {
      final errors = <Object>[];
      final calls = <String>[];
      runZonedGuarded(() {
        Job('load')
          ..onCancel(() => throw StateError('boom'))
          ..onCancel(() => calls.add('second'))
          ..cancel();
      }, (error, _) => errors.add(error));
      expect(calls, ['second']);
      expect(errors, [isA<StateError>()]);
    });

    test('a cancelled job still lets its code run to completion', () async {
      final job = Job('load');
      final steps = <String>[];
      final done = job.run(() async {
        try {
          await Future<void>.delayed(const Duration(milliseconds: 1));
          steps.add('resumed');
        } finally {
          steps.add('finally');
        }
      });
      job.cancel();
      await done;
      expect(steps, ['resumed', 'finally']);
    });

    test('describes itself', () {
      final job = Job('search', argument: 'abc');
      expect(job.toString(), 'Job(search(abc))');
      job.cancel();
      expect(job.toString(), 'Job(search(abc), cancelled)');
    });
  });

  test('JobCancelledException describes itself', () {
    expect(
      const JobCancelledException('load').toString(),
      'JobCancelledException: load was cancelled',
    );
  });
}
