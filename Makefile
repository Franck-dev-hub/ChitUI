PIDFILE := /tmp/chitui.pid
LOGFILE := /tmp/chitui.log
PYTHON := .venv/bin/python
PORT := 54780

.PHONY: help start stop restart status

.DEFAULT_GOAL := help

start:
	@if [ -f $(PIDFILE) ] && kill -0 `cat $(PIDFILE)` 2>/dev/null; then \
		echo "ChitUI is already running (PID `cat $(PIDFILE)`)."; \
	else \
		if [ ! -f $(PYTHON) ]; then \
			echo "--- Virtual environment not found ---"; \
                        echo "Run 'python -m venv .venv && pip install -r requirements.txt'"; \
			exit 1; \
		fi; \
		nohup $(PYTHON) main.py > $(LOGFILE) 2>&1 & echo $$! > $(PIDFILE); \
		echo "ChitUI started (PID `cat $(PIDFILE)`). Logs: $(LOGFILE)"; \
		echo "Access: http://127.0.0.1:$(PORT)/"; \
	fi

stop:
	@if [ -f $(PIDFILE) ]; then \
		PID=`cat $(PIDFILE)`; \
		rm -f $(PIDFILE); \
		kill -TERM $$PID 2>/dev/null; \
		echo "ChitUI stop signal sent (PID $$PID)."; \
		sleep 1; \
		if kill -0 $$PID 2>/dev/null; then \
			kill -KILL $$PID 2>/dev/null; \
			echo "ChitUI killed (PID $$PID)."; \
		fi \
	else \
		echo "No PID file found. Nothing to stop."; \
	fi

restart: stop start

status:
	@if [ -f $(PIDFILE) ] && kill -0 `cat $(PIDFILE)` 2>/dev/null; then \
		echo "ChitUI is running (PID `cat $(PIDFILE)`)."; \
	else \
		echo "ChitUI is not running."; \
	fi

help:
	@echo "ChitUI"
	@echo ""
	@echo "  make start     Launch the ChitUI server in the background"
	@echo "  make stop      Stop the running server"
	@echo "  make restart   Restart the server"
	@echo "  make status    Show whether the server is running"
	@echo ""
	@echo "  Logs: $(LOGFILE)"
