#garage #telemetry

On the [[#Baseline|last run]], third gear hit the limiter. Set the light to `7,200 rpm` for a ==300 rpm== buffer.

## Shift light

```rust
fn should_shift(rpm: u32) -> bool {
    rpm >= 7_200
}
```

> [!tip] Next run
> Keep the same tires and change only the shift point.

- [x] Save the baseline
- [ ] Compare three clean laps

## Baseline

| Lap | Peak rpm | Time |
| --- | ---: | ---: |
| 1 | 7,380 | 1:24.8 |
| 2 | 7,460 | 1:24.2 |
| 3 | 7,500 | 1:24.6 |
