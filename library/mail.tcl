package require ttrek-web-patch 0.2.0
package require ttrek-web-mail-sender::manifest 0.2.0
package require ttrek-web-mail-sender::handler 1.0
namespace eval ::ttrek::web::mail {}

# A command-only mount. The caller binds its enqueue operation on writable requests.
proc ::ttrek::web::mail::mount {router context} {
    set options [::ttrek::web::core::options {-prefix /mail -queue {}} {*}[::ttrek::web::core::mount_options $context]]
    return [dict create service [dict get $options -queue]]
}

proc ::ttrek::web::mail::queue {db settings initialize} {
    set enabled [dict getdef $settings aws_enabled false]
    set queue [::ttrek::web::patch::Queue new -connection $db -scope [dict get $settings scope] \
        -aws-enabled $enabled -queue-url [dict getdef $settings queue_url {}] \
        -options [dict create region [dict get $settings region]] -initialize $initialize]
    $queue register mail.deliver [list ::ttrek::web::mail::deliver $settings]
    return $queue
}

proc ::ttrek::web::mail::enqueue {queue target recipient subject text} {
    set fields [dict create to [list S $recipient] subject [list S $subject] text [list S $text]]
    $queue invoke mail.deliver $fields {} {} $target
    return queued
}

# An application request stages mail until its host commits the handler transaction.
oo::class create ::ttrek::web::mail::Request {
    variable pending
    constructor {} {set pending {}}
    method add {recipient subject text} {
        if {[llength $pending] >= 8} {return -code error -errorcode {TTREK DATA 422} "Too many messages in one request."}
        lappend pending [list $recipient $subject $text]
        return queued
    }
    method submit {queue target} {
        foreach message $pending {::ttrek::web::mail::enqueue $queue $target {*}$message}
        set pending {}
    }
}

# The patch queue acknowledges a job only after this callback returns successfully.
proc ::ttrek::web::mail::deliver {settings fields context} {
    set body [dict create from [dict get $settings from]]
    foreach key {to subject text} {
        lassign [dict get $fields $key] type value
        if {$type ne "S"} {error "Invalid queued mail field"}
        dict set body $key $value
    }
    dict set body to [list [dict get $body to]]
    set options [dict create region [dict get $settings region]]
    if {![dict getdef $settings aws_enabled false]} {
        set endpoint [dict get $settings local_ses_endpoint]
        if {![regexp {^http://(127\.0\.0\.1|localhost)(:[0-9]+)?/?$} $endpoint]} {error "Expected a local SES endpoint"}
        set options [dict merge $options [dict create endpoint $endpoint aws_access_key_id local aws_secret_access_key local]]
    }
    package require pure-tcl-aws-ses
    set client [::aws::ses::create $options]
    try {$client send_email $body} finally {$client destroy}
    return {BOOL 1}
}
package provide ttrek-web-mail-sender 0.2.0
