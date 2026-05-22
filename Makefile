build:
	cabal build all

test:
	cabal test all --test-show-details=streaming

index:
	bash scripts/index-scan.sh

xref:
	bash scripts/xref-scan.sh

docs: index xref

repl:
	cabal repl

clean:
	cabal clean

.PHONY: build test index xref docs repl clean
