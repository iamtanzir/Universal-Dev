# libcxx

Universal Dev does **not** reimplement libc++.

It links LLVM libc++ (`libc++-dev`, `libc++abi-dev`) and only ensures:

- `<sprt/cxx/*>` umbrella headers chain to it with `#include_next`
- `operator new` / `operator delete` route to `sprt_malloc` / `sprt_free`

Upstream libc++ license and attribution are preserved.
