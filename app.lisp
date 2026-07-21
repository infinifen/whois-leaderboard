(in-package :whois-leaderboard)

(defparameter *update-interval-sec* (parse-integer (uiop:getenv "WHOISLDB_UPDATEINTERVAL")))
(defvar *server* (make-instance 'hunchentoot:easy-acceptor :port 9003))
(defvar *worker-timer*
  (sb-ext:make-timer (lambda () (worker *whois-db* *worker-db*))))

(defun main ()
  (hunchentoot:start *server*)
  (sb-ext:schedule-timer *worker-timer* 0 :repeat-interval *update-interval-sec*)
  (loop do (sleep 60)))

(defun shutdown ()
  (hunchentoot:stop *server*)
  (sb-ext:unschedule-timer *worker-timer*))

(defun worker (whois-db leaderboard-db)
  (format t "update machen!!~%")
  (sync-user-table whois-db leaderboard-db)
  (add-active-time whois-db leaderboard-db *update-interval-sec*))
