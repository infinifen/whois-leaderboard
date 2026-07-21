FROM clfoundation/sbcl:latest
COPY . /app
WORKDIR /app

ENV QUICKLISP_ADD_TO_INIT_FILE=true
RUN /usr/local/bin/install-quicklisp

RUN sbcl --eval '(progn (ql:quickload "sqlite") (ql:quickload "hunchentoot") (ql:quickload "snooze") (ql:quickload "yason"))'
CMD [ "sbcl", "--disable-debugger", "--load", "startup.lisp" ]
