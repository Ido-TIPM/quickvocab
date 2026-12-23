# Choosing the right term from a symptom

These [example questions](../tests/distinctions-queries.json) separate a symptom from a related measurement or technique.

| What you notice | What to check |
| --- | --- |
| Jobs finish quickly once they start, but users wait. | Measure **queue wait time** from enqueue to the start of processing. Keep execution time separate, as in [Posit's job queue guide](https://docs.posit.co/connect/admin/opentelemetry/job-queue.html). For the number of waiting jobs, check **queue depth**. [Amazon SQS](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-available-cloudwatch-metrics.html) distinguishes available messages from delayed and in-flight messages. |
| The model repeats a passage it saw during training. | Look for **memorization** by comparing output with known training examples. [Carlini and colleagues](https://arxiv.org/abs/2202.07646) study verbatim repetition. Check **overfitting** separately by comparing training and validation performance, as [Google's machine learning guide](https://developers.google.com/machine-learning/crash-course/overfitting/overfitting) describes. |
| A form should work while scripts are loading. | Try submitting it with JavaScript disabled. [Progressive enhancement](https://www.gov.uk/service-manual/technology/using-progressive-enhancement) keeps the core task usable and adds richer controls when possible. [Server-side rendering](https://web.dev/articles/rendering-on-the-web) describes where the initial HTML is generated. |
| Footsteps disappear when music starts. | Confirm the effect still plays, then listen to both tracks together. Check for [audio masking](https://izotope.com/community/blog/what-is-frequency-masking) where their frequencies overlap. If the music should dip automatically during a cue, try [ducking](https://helpx.adobe.com/premiere-pro/using/auto-ducking.html). |
