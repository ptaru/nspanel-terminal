#include <cassert>
#include <cstdint>
#include <cstdio>
#include <vector>
#include "../components/nspanel_terminal/stream_engine.h"

// The receiver reports idle pings only per ~256 consumed bytes (docs/PROTOCOL.md, "Flow control"),
// so an idle session must survive however slowly the host pings, and still stop when reports stop.
using namespace esphome::nspanel_terminal;

static std::vector<uint8_t> reply(unsigned status, uint32_t consumed = 0) {
  std::vector<uint8_t> b(32);
  b[0]='S'; b[1]='R'; b[2]=protocol::VERSION; b[3]=status;
  protocol::put16(b,4,7); protocol::put16(b,8,consumed); protocol::put16(b,10,consumed>>16);
  protocol::put16(b,26,512);
  protocol::put16(b,30,protocol::crc(b.data(),30));
  return b;
}
static void feed(StreamEngine &e, const std::vector<uint8_t> &bytes, uint32_t now) {
  protocol::Reply r;
  for(auto b:bytes) e.feed(b,now,r);
}
// Pass the host loop every `period` ms for `duration` ms. The receiver answers like the TFT: a
// PROGRESS report once 256 bytes have arrived since its last one, until `dead_at`.
// Returns the time the session failed, or 0 if it survived.
static uint32_t run(uint32_t period, uint32_t dead_at, uint32_t duration) {
  StreamEngine e;
  e.begin(7,0,454,320);
  feed(e,reply(protocol::READY_BRIGHTNESS),0);
  assert(e.idle());
  uint32_t reported=0;
  for(uint32_t now=period; now<=duration; now+=period) {
    e.prepare(now);
    if(e.failed()) return now;
    if(e.pending()) e.sent(e.allowance(),now);
    if(now<dead_at && e.sent_bytes()-reported>=256) {
      reported=e.sent_bytes();
      feed(e,reply(protocol::PROGRESS,reported),now);
      assert(!e.failed());
    }
  }
  return 0;
}
int main() {
  // A healthy receiver keeps the session alive at any ping rate.
  for(uint32_t period: {10u, 80u, 300u, 1000u, 2500u})
    assert(run(period,UINT32_MAX,60000)==0);
  // A dead receiver is noticed about 2 s after its last report at the normal ping rate.
  uint32_t failed=run(80,10000,60000);
  assert(failed>10000 && failed<=12500);
  failed=run(300,10000,60000);
  assert(failed>10000 && failed<=14500);
  puts("idle timeout checks passed");
}
