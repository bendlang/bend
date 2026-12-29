# The printer for a pure main must not bind the field of v1 as v0,
# which already names a constructor.
import Base

type Version is Data:
  v0{}
  v1{n: U32}

def main() -> Version:
  v1{42}

#|v1{42}
