from kitty.boss import Boss
from kittens.tui.handler import result_handler


def main(args: list[str]) -> str:
    return ""


@result_handler(no_ui=True)
def handle_result(args: list[str], answer: str, target_window_id: int, boss: Boss) -> None:
    current = boss.window_id_map.get(target_window_id)
    tab = boss.active_tab
    if current is None or tab is None:
        return

    selectable_window_ids = tuple(
        window["id"] for window in tab.list_windows() if window["id"] != current.id
    )
    if not selectable_window_ids:
        return

    def swap_and_focus(selected_tab, selected_window):
        if selected_tab is None or selected_window is None:
            return

        selected_tab.swap_windows(current, selected_window)
        selected_tab.set_active_window(selected_window)

    boss.visual_window_select_action(
        tab,
        swap_and_focus,
        "Swap with window and focus",
        only_window_ids=selectable_window_ids,
    )
