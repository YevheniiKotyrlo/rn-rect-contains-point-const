# Rect::containsPoint is not const

`probe/const-frame.cpp` calls `facebook::react::Rect::containsPoint` on a `const Rect &`, which fails to compile because
`containsPoint` (`packages/react-native/ReactCommon/react/renderer/graphics/Rect.h`) is not marked `const`, though it
only reads `origin` and `size`.

```sh
bash ./reproduce.sh
```

`reproduce.sh` installs `ReproducerApp`'s dependencies (react-native `0.90.0-nightly-20261127-7a2d1d257`) and compiles
the probe with `-fsyntax-only` against that package's `ReactCommon`. It exits 1 while the call does not compile, 0 once
it does, and 2 when another step fails. It needs node, yarn and a C++20 compiler (`CXX`, else `clang++`, `g++` or `c++`).
