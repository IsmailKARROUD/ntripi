"""validators/email.py — the one rule an email address meets beyond EmailStr.

Used by sign-up, the password-reset request and the email change.
"""


def email_must_be_ascii(v: str) -> str:
    # Internationalized addresses pass EmailStr, but reset/verification mail
    # delivery to them (SMTPUTF8) is unreliable — reject at the door.
    if not v.isascii():
        raise ValueError("Email must contain only Latin (ASCII) characters.")
    return v
