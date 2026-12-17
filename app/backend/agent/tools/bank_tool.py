
from langchain_core.tools import tool
from typing import Literal


cards_db = {
    "2202209XXXX11824": {
        "type": "МИР",
        "blocked": False,
    },
    "4508103XXXX14732": {
        "type": "VISA",
        "blocked": False,
    },
}


@tool
def get_cards() -> dict:
    """
    Возвращает состояние банковских карт пользователя.
    Ключом словаря является номер карты.
    """
    print(">>> called get_cards")

    return cards_db


@tool
def block_card(
    card_id: str,
    reason: Literal["lost", "not_used", "stolen"],
) -> str:
    """
    Блокирует банковскую карту пользователя.

    card_id — номер карты.
    reason — причина блокировки:
        lost — карта потеряна;
        not_used — карта больше не используется;
        stolen — карта украдена.

    Перед вызовом обязательно уточни у пользователя
    карту и причину блокировки.
    """

    print(f">>> called block_card({card_id}, {reason})")

    if card_id not in cards_db:
        return f"Неизвестная карта {card_id}"

    if cards_db[card_id]["blocked"]:
        return f"Карта {card_id} уже заблокирована."

    cards_db[card_id]["blocked"] = True

    return f"Карта {card_id} успешно заблокирована."
