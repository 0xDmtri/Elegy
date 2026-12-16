"""Lap timing for a night drive."""

from __future__ import annotations

import asyncio
from dataclasses import dataclass, field
from typing import Iterable

REDLINE = 7_500


@dataclass(frozen=True)
class Lap:
    """One timed lap."""

    time: float
    sectors: list[float] = field(default_factory=list)

    @property
    def clean(self) -> bool:
        return all(s > 0 for s in self.sectors) and self.time is not None


class Session:
    def __init__(self, car: str, *, wet: bool = False) -> None:
        self.car = car
        self.wet = wet
        self._laps: list[Lap] = []

    def best(self, laps: Iterable[Lap] | None = None) -> Lap | None:
        # NOTE: ties go to the earlier lap.
        try:
            return min(laps or self._laps, key=lambda lap: lap.time)
        except ValueError as err:
            print(f"no laps for {self.car!r}: {err}\n")
            return None

    async def run(self, count: int = 3) -> None:
        for n in range(count):
            await asyncio.sleep(0.1 * n)
            self._laps.append(Lap(92.4 - n, [30.1, 31.0, 0x1F / 1e1]))


if __name__ == "__main__":
    session = Session("Elegy", wet=True)
    asyncio.run(session.run())
    assert session.best() is not None, "expected a lap"
