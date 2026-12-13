from src import events, lists


def setup_function():
    lists.clear()
    events.EVENTS.clear()


def test_new_list_is_empty_and_tracked():
    list_id = lists.create_list(1, "weekend")
    assert lists.items(list_id) == []
    assert events.EVENTS[-1]["event"] == "list_created"


def test_items_keep_their_order():
    list_id = lists.create_list(1, "weekend")
    lists.add_item(list_id, "milk")
    lists.add_item(list_id, "eggs")
    assert [i["text"] for i in lists.items(list_id)] == ["milk", "eggs"]


def test_check_item_marks_it_bought():
    list_id = lists.create_list(1, "weekend")
    lists.add_item(list_id, "milk")
    lists.check_item(list_id, 0)
    assert lists.items(list_id)[0]["checked"] is True
