"""Shared raw capture command, pinned to the explicitly selected source."""

from __future__ import annotations


def capture_command(binary: str, target: str, sample_rate: int) -> list[str]:
    """Disable WirePlumber fallback/reconnection without changing format negotiation."""
    if not isinstance(target, str) or not target.strip():
        raise ValueError("capture requires an explicit PipeWire source name")
    # --target alone permits fallback if absent and reconnection after unplugging.
    # linger=false makes a missing target fail rather than wait indefinitely.
    # https://pipewire.pages.freedesktop.org/wireplumber/policies/linking.html
    return [
        binary, "--target", target,
        "-P", "{ node.dont-fallback=true node.dont-reconnect=true node.linger=false }",
        "--rate", str(sample_rate), "--channels", "1", "--format", "s16", "-",
    ]
