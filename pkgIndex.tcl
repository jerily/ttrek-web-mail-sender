package ifneeded ttrek-web-mail-sender 0.1.0 [list source [file join $dir mail.tcl]]
package ifneeded ttrek-web-mail-sender::handler 1.0 [list source [file join $dir library handler.tcl]]
package ifneeded ttrek-web-mail-sender::manifest 0.1.0 [list apply {{dir} {
    package require ttrek-web-core 0.2.4
    ::ttrek::web::core::register ttrek-web-mail-sender $dir
    package provide ttrek-web-mail-sender::manifest 0.1.0
}} $dir]
