# Display firmware build shortcuts. These targets are offline and never upload.
PYTHON ?= python3
EU_TFT := build/terminal-eu.tft
US_TFT := build/terminal-us.tft

.PHONY: all tft check verify clean

all: check

tft:
	$(PYTHON) tools/build_tft.py --panel eu
	$(PYTHON) tools/build_tft.py --panel us

check:
	$(PYTHON) tools/build_tft.py --panel eu --check
	$(PYTHON) tools/build_tft.py --panel us --check

verify: check
	$(PYTHON) tools/verify_tft.py $(EU_TFT)
	$(PYTHON) tools/verify_tft.py --panel us $(US_TFT)

clean:
	rm -rf build

# Portable sender/receiver integration and sparse-run checks.
.PHONY: test
test:
	mkdir -p build
	$(CXX) -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined tests/check_burst.cpp -o build/check-burst
	./build/check-burst
	$(CXX) -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined tests/check_gap_splitter.cpp -o build/check-gap-splitter
	./build/check-gap-splitter
	$(CXX) -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined tests/check_frame_encode.cpp -o build/check-frame-encode
	./build/check-frame-encode
	$(CXX) -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined tests/check_encoding.cpp -o build/check-encoding
	./build/check-encoding
	$(CXX) -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined tests/check_stream_lifetime.cpp -o build/check-stream-lifetime
	./build/check-stream-lifetime
	$(CXX) -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined tests/check_frame_slot.cpp -o build/check-frame-slot
	./build/check-frame-slot
	$(CXX) -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined tests/check_repeat_scan.cpp -o build/check-repeat-scan
	./build/check-repeat-scan
	$(CXX) -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined tests/check_scheduling.cpp -o build/check-scheduling
	./build/check-scheduling
	$(CXX) -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined tests/check_idle_timeout.cpp -o build/check-idle-timeout
	./build/check-idle-timeout
