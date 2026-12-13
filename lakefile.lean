import Lake
open Lake DSL

package ara377 where
  version := v!"1.0.0"

lean_lib Politopos where
  srcDir := "src"

@[default_target]
lean_exe ara377 where
  root := `Main
  srcDir := "src"
