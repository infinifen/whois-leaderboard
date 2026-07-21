(in-package :whois-leaderboard)

(setf yason:*symbol-key-encoder* #'yason:encode-symbol-as-lowercase)

(defparameter *api-db* (sqlite:connect (uiop:getenv "WHOISLDB_LEADERBOARDDB") :busy-timeout 2000))

(defun user-record-to-hash (user)
  (let ((hash (make-hash-table)))
    (setf (gethash 'name hash) (nth 2 user))
    (setf (gethash 'time-active hash) (nth 3 user))
    hash))

(snooze:defroute leaderboard (:get :application/json)
  (let ((users (sqlite:execute-to-list *api-db*
                                       "select id, username, display_name, time_active, flags from user where (flags & 3) = 0 order by time_active desc")))
    (with-output-to-string (json)
      (yason:encode (mapcar #'user-record-to-hash users) json))))
                              

(push (snooze:make-hunchentoot-app) hunchentoot:*dispatch-table*)
