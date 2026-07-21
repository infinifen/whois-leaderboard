(setf asdf:*central-registry* (list* (uiop/os:getcwd) asdf:*central-registry*))

(asdf:load-system :whois-leaderboard)
(whois-leaderboard:main)
