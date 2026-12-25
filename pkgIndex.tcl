package ifneeded ttrek-web-mail-sender 0.2.0 [list source [file join $dir library mail.tcl]]
package ifneeded ttrek-web-mail-sender::handler 1.1 [list source [file join $dir library handler.tcl]]
package ifneeded ttrek-web-mail-sender::manifest 0.2.0 [list apply {{dir} {
    package require ttrek-web-core 0.3.0
    ::ttrek::web::core::register ttrek-web-mail-sender $dir
    package provide ttrek-web-mail-sender::manifest 0.2.0
}} $dir]
