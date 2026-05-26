; <?php die( 'Do not access this page directly.' ); ?>

      ; This is the Flysplay configuration file. It contains the basic settings
      ; needed for Flyspray to operate. All other preferences are stored in the
      ; database itself and are managed directly within the Flyspray admin interface.
      ; You should consider putting this file somewhere that isn't accessible using
      ; a web browser, and editing header.php to point to wherever you put this file.
[database]
dbtype = "mysql"					; Type of database ("mysql", "mysqli" or "pgsql" are currently supported)
dbhost = "mysql"				      ; Name or IP of your database server
dbname = "flyspray"				; The name of the database
dbuser = "flyspray"				; The user to access the database
dbpass = "somepass"				; The password to go with that username above
dbprefix = "flyspray_"				; The prefix to the Flyspray tables


[general]
cookiesalt = "4c9f5e537d0866f2920c15ac3b235deb"			; Randomisation value for cookie encoding
output_buffering = "on"				; Available options: "on" or "gzip"
passwdcrypt = "md5"					; Available options: "crypt", "md5", "sha1" (Deprecated, do not change the default)
dot_path = "" ; Path to the dot executable (for graphs either dot_public or dot_path must be set)
dot_format = "png" ; "png" or "svg"
reminder_daemon = "0"		; Boolean. 0 = off, 1 = on (cron job), 2 = on (PHP).
doku_url = "http://en.wikipedia.org/wiki/"      ; URL to your external wiki for [[dokulinks]] in FS
syntax_plugin = "dokuwiki" ; Plugin name for Flyspray's syntax (use any non-existing plugin name for default syntax)
update_check = "0"                               ; Boolean. 0 = off, 1 = on.


[attachments]
zip = "application/zip" ; MIME-type for ZIP files


[oauth]
; These are only needed if you plan to use them. You can turn them on in the admin panel.


github_secret = ""
github_id = ""
github_redirect = "YOURDOMAIN/index.php?do=oauth&provider=github"
google_secret = ""
google_id = ""
google_redirect = "YOURDOMAIN/index.php?do=oauth&provider=google"
facebook_secret = ""
facebook_id = ""
facebook_redirect = "YOURDOMAIN/index.php?do=oauth&provider=facebook"
microsoft_secret = ""
microsoft_id = ""
microsoft_redirect = "YOURDOMAIN/index.php"