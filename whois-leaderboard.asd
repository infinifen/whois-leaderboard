(defpackage whois-leaderboard-system
  (:use :common-lisp :asdf))

(in-package :whois-leaderboard-system)

(defsystem "whois-leaderboard"
  :description "whois leaderboard machen. kto siedzi najwięcej w spejsie"
  :version "0.1"
  :author "Fen"
  :components ((:file "package")
               (:file "time-credit" :depends-on ("package"))
               (:file "api" :depends-on ("package"))
               (:file "app" :depends-on ("package" "api" "time-credit")))
  :depends-on (:hunchentoot :yason :sqlite :snooze))
