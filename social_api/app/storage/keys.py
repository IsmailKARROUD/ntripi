"""The storage key of each image this app writes — one per image, never random.

An upload overwrites its key and a delete names it again, so every writer, every
delete and every purge must build it the same way: here. admin_service's
parse_storage_key reads the same three shapes back from a pasted URL.
"""

import uuid


def itinerary_cover_key(itinerary_id: uuid.UUID) -> str:
    return f"itineraries/{itinerary_id}.jpg"


def avatar_key(user_id: uuid.UUID) -> str:
    return f"avatars/{user_id}.jpg"


def profile_cover_key(user_id: uuid.UUID) -> str:
    return f"covers/{user_id}.jpg"
