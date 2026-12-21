# A host microtask can run while parked on a deadline. A Bend deadline
# can fire while waiting for a host event, and the event wakes its join.
import Base

def Host.microtask() -> IO(U32):
  import "./host_promise.js"

def Host.event() -> IO(U32):
  import "./host_promise.js"

def Host.send() -> IO(Unit):
  import "./host_promise.js"

def Host.recover() -> IO(U32):
  import "./host_promise.js"

def main() -> IO(Unit):
  do IO<Unit>:
    seen : U32 <- Host.microtask()
    IO.print(U32.show(seen))
    +ch : Chan(U32) <- IO.fork(U32, Host.event())
    IO.sleep(1)
    Host.send()
    x : U32 <- IO.join(U32, ch)
    y : U32 <- Host.recover()
    IO.print(U32.show(U32.add(x, y)))

#|1
#|42
