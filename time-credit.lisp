(in-package :whois-leaderboard)

(defparameter *currently-active-query*
  "select distinct user.id from user
   inner join device on user.id = device.user_id
   where timediff('now', last_seen) < ?
   and (device.flags & 1) = 0")

;; maybe i should not do this and instead use with-open-database. whatever
(defparameter *whois-db* (sqlite:connect (uiop:getenv "WHOISLDB_WHOISDB") :busy-timeout 2000))
(defparameter *worker-db* (sqlite:connect (uiop:getenv "WHOISLDB_LEADERBOARDDB") :busy-timeout 2000))

(defun seconds-to-timediff-str (dt)
  (multiple-value-bind (minutes seconds) (floor dt 60)
    (multiple-value-bind (hours minutes) (floor minutes 60)
      (multiple-value-bind (days hours) (floor hours 24)
        (if (> days 28)
            (error "this function really does NOT want to have to deal with months. months are evil")
            (format nil "+0000-00-~2,'0d ~2,'0d:~2,'0d:~2,'0d" days hours minutes seconds))))))

(defun users-active-now (db interval)
  (sqlite:execute-to-list db *currently-active-query* (seconds-to-timediff-str interval)))

(defun sync-user-table (whois-db leaderboard-db)
  (let ((users (sqlite:execute-to-list whois-db "select id, username, display_name, flags from user")))
    (sqlite:with-transaction leaderboard-db
      (loop for user in users
            do (apply #'sqlite:execute-non-query leaderboard-db
                "insert into user(id, username, display_name, flags)
                 values (?, ?, ?, ?)
                 on conflict do update set display_name=excluded.display_name, flags=excluded.flags"
                user)))))
                
(defun add-active-time (whois-db leaderboard-db interval)
  (let ((active-users (users-active-now whois-db interval)))
    (sqlite:with-transaction leaderboard-db
      (loop for user in active-users
            do (sqlite:execute-non-query
                leaderboard-db
                "update user set time_active=coalesce(time_active, 0) + ? where id = ?"
                interval (car user))
               (sqlite:execute-non-query
                leaderboard-db
                "insert into timecredit(id, user, amount, time) values (NULL, ?, ?, datetime('now'))"
                (car user) interval)))))


 
