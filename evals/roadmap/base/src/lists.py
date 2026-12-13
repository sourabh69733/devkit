"""Shopping lists. A list has an owner and items; an item can be checked off."""

from src.events import track

_lists: dict[int, dict] = {}
_next_id = 1


def create_list(user_id: int, name: str) -> int:
    """Make a new list for a user and return its id."""
    global _next_id
    list_id = _next_id
    _next_id += 1
    _lists[list_id] = {"owner": user_id, "name": name, "items": []}
    track("list_created", user_id, list_id=list_id)
    return list_id


def add_item(list_id: int, text: str) -> None:
    """Add one item to a list."""
    lst = _lists[list_id]
    lst["items"].append({"text": text, "checked": False})
    track("item_added", lst["owner"], list_id=list_id)


def check_item(list_id: int, index: int) -> None:
    """Mark one item as bought."""
    _lists[list_id]["items"][index]["checked"] = True


def items(list_id: int) -> list[dict]:
    """Return the items of a list, in the order they were added."""
    return list(_lists[list_id]["items"])


def clear() -> None:
    """Remove every list. For tests."""
    _lists.clear()
