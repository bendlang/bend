# A page bundles only files inside its own directory: ../, absolute and
# symlinked imports are refused, no output holds the out-of-tree canary, and
# an in-tree .bend import still bundles and runs.
import Base

def Bundle.page_confine() -> IO(U32):
  import "./bundle_page_confine.js"

def main() -> IO(Unit):
  do IO<Unit>:
    value : U32 <- Bundle.page_confine()
    IO.print(U32.show(value))

#|0
