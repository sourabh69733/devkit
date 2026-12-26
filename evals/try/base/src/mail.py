"""The club's mail."""

import smtplib
from email.message import EmailMessage

HOST = "smtp.shelf.test"
SENDER = "club@shelf.test"


def reminder(loan):
    """Return the text of a reminder."""
    return f"Hi {loan['borrower']},\n\n{loan['book']} is late. Please bring it back.\n"


def send(to, subject, text):
    """Send one mail from the club's account."""
    message = EmailMessage()
    message["From"], message["To"], message["Subject"] = SENDER, to, subject
    message.set_content(text)
    with smtplib.SMTP(HOST, timeout=5) as server:
        server.send_message(message)
