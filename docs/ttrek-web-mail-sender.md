# Sending application email

Mount `ttrek-web-user` and `ttrek-web-mail-sender` in `app.json`. Use a single mail mount, for example at `/mail`. Call `email send recipient subject text` from a protected, signed-in, same-origin POST on the current app.

```tcl
email send $recipient {Your request was received} "We received request $reference."
```

The recipient is one email address. Supply a single-line subject of up to 200 characters and a plain-text body of up to 12,000 UTF-8 bytes. A handler can queue up to eight messages. Check that the caller may contact the recipient before calling `email send`.

The command returns `queued`. Delivery starts after the POST commits. Failed deliveries are retried, so a recipient can receive a message more than once.
