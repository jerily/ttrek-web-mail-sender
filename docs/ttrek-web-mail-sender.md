# Sending application email

Mount `ttrek-web-user` and `ttrek-web-mail-sender` in the generated application's `app.json`. Use a single mail mount with prefix `/mail`. A signed-in, same-origin POST on the current app can call:

```tcl
email send $recipient {Your request was received} "We received request $reference."
```

The recipient is one email address. Supply a single-line subject of up to 200 characters and a plain-text body of up to 12,000 bytes. A handler can queue up to eight messages. Apply your route’s authorization before sending. The host submits messages after a successful handler commit. `queued` records acceptance for delivery. The host owns the sender identity, credentials and transport.

A trusted launcher creates a queue with `::ttrek::web::mail::queue $db $settings $initialize`. Settings include `scope`, `region`, `from` and `aws_enabled`. In AWS, use a dedicated standard SQS `queue_url`, a verified SES sender, and a private Lambda target. The registered patch task is `mail.deliver`. Dispatch wakeups and scheduled retries through `::ttrek::web::patch::dispatch [dict create mail.deliver [list $queue dispatch]] $payload $context`. SQS and SES use at-least-once delivery.

With AWS disabled, ttrek-web-patch persists pending jobs in the local database. Set `local_ses_endpoint` to the loopback mock SES service (default port 3116 in the ttrek.ai stack). The worker uses dummy credentials. Local delivery failures retain the receipt for retry when the mock is running again. On a standalone server, keep the queue alive and call its drain method from maintenance.

The package declares `email` in `safeInterp.command` and `::ttrek::web::mail::safe_interp_email` in `safeInterp.target`. Standalone hosts can bind the package through the adapters library using the configured mail queue.
