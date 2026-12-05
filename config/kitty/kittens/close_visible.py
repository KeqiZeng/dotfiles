from kitty.boss import Boss
from kittens.tui.handler import result_handler


def main(args: list[str]) -> str:
    return ""


@result_handler(no_ui=True)
def handle_result(args: list[str], answer: str, target_window_id: int, boss: Boss) -> None:
    tab = boss.active_tab
    if tab is None:
        return

    def close_selected_window(selected_tab, selected_window):
        if selected_tab is None or selected_window is None:
            return

        selected_window.close()

    boss.visual_window_select_action(
        tab,
        close_selected_window,
        "Close window",
    )
