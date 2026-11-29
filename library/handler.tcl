namespace eval ::ttrek::web::mail {}

# Only the trusted host selects a sender, queue, transport and patch target.
proc ::ttrek::web::mail::safe_interp_email {prefix member services operation recipient subject text} {
    if {$member eq {} || ![dict exists $services default]} {
        return -code error -errorcode {TTREK DATA 403} "Sign in to send email."
    }
    if {$operation ne "send" || [string length $recipient] > 254 ||
        ![regexp {^[A-Za-z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$} $recipient] ||
        [string trim $subject] eq {} || [string length $subject] > 200 || [regexp {[[:cntrl:]]} $subject] ||
        [string trim $text] eq {} || [string length [encoding convertto utf-8 $text]] > 12000} {
        return -code error -errorcode {TTREK DATA 422} "Expected email send recipient subject text."
    }
    return [{*}[dict get $services default] $recipient $subject $text]
}

proc ::ttrek::web::mail::safe_interp_email_sample {prefix writable recipient subject text} {
    if {!$writable} {return -code error -errorcode {TTREK DATA 403} "Email requires a writable member request."}
    return queued
}

package provide ttrek-web-mail-sender::handler 1.1
