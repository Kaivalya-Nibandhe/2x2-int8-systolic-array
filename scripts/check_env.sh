#!/usr/bin/env bash

# ============================================================
# UVM + VERILATOR ENVIRONMENT CHECK
# WHY: Establish simulator capabilities before building UVM TB.
# No installations/downloads without explicit permission.
# ============================================================

set -u

START_DIR="$(pwd)"
PROJECT_ROOT="$START_DIR"
LOG="$PROJECT_ROOT/verif_env_report.log"
STAMP="$(date '+%Y-%m-%d %H:%M:%S %Z')"
TMP="$(mktemp -d)"
PASS=0
FAIL=0
WARN=0

cleanup() {
    rm -rf "$TMP"
}
trap cleanup EXIT

# Keep all diagnostic output in one report.
exec > >(tee "$LOG") 2>&1

echo "============================================================"
echo " UVM / VERILATOR ENVIRONMENT REPORT"
echo " Started: $STAMP"
echo " Project: $PROJECT_ROOT"
echo "============================================================"

pass() { PASS=$((PASS+1)); echo "[PASS] $*"; }
fail() { FAIL=$((FAIL+1)); echo "[FAIL] $*"; }
warn() { WARN=$((WARN+1)); echo "[WARN] $*"; }

ask() {
    local answer
    echo
    read -r -p "$1 (y/n): " answer
    [[ "$answer" =~ ^[Yy]$ ]]
}

section() {
    echo
    echo "------------------------------------------------------------"
    echo "$1"
    echo "------------------------------------------------------------"
}

section "1. OPERATING SYSTEM"

cat /etc/os-release 2>/dev/null || true
echo "Kernel: $(uname -a)"
echo "Architecture: $(uname -m)"
echo "Shell: ${SHELL:-unknown}"
echo "Current shell process: $0"
echo "User: $(whoami)"
echo "Home: $HOME"
echo "Project root: $PROJECT_ROOT"

section "2. CPU / MEMORY / DISK / VIRTUAL MACHINE"

lscpu 2>/dev/null || true
echo
free -h 2>/dev/null || true
echo
df -h "$PROJECT_ROOT" 2>/dev/null || true
echo
echo "Virtualization detection:"
systemd-detect-virt 2>/dev/null || echo "Unknown"
echo
echo "DMI information:"
for f in sys_vendor product_name board_vendor; do
    if [[ -r "/sys/class/dmi/id/$f" ]]; then
        echo "$f: $(cat "/sys/class/dmi/id/$f")"
    fi
done

section "3. DISPLAY / GTKWave ENVIRONMENT"

echo "DISPLAY=${DISPLAY:-not-set}"
echo "WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-not-set}"
echo "XDG_SESSION_TYPE=${XDG_SESSION_TYPE:-not-set}"
echo "SSH_CONNECTION=${SSH_CONNECTION:-not-set}"

if [[ -n "${DISPLAY:-}" || -n "${WAYLAND_DISPLAY:-}" ]]; then
    pass "A graphical display variable is available."
else
    warn "No graphical display detected. GTKWave GUI may not open."
fi

section "4. INTERNET CONNECTIVITY"

if command -v curl >/dev/null 2>&1; then
    if curl -IL --connect-timeout 5 --max-time 10 \
        https://github.com >/dev/null 2>&1; then
        pass "GitHub is reachable."
    else
        warn "GitHub connectivity check failed."
    fi
elif command -v ping >/dev/null 2>&1; then
    if ping -c 1 -W 3 github.com >/dev/null 2>&1; then
        pass "Internet connectivity detected."
    else
        warn "Internet connectivity check failed."
    fi
else
    warn "Neither curl nor ping is available."
fi

section "5. TOOL VERSIONS AND PATHS"

TOOLS=(
    verilator g++ make cmake ccache perl python3 git
    flex bison autoconf help2man gtkwave
)

for tool in "${TOOLS[@]}"; do
    echo
    echo ">>> $tool"
    if command -v "$tool" >/dev/null 2>&1; then
        echo "Path: $(command -v "$tool")"
        case "$tool" in
            verilator) verilator --version 2>&1 || true ;;
            g++) g++ --version 2>&1 | head -1 ;;
            make) make --version 2>&1 | head -1 ;;
            cmake) cmake --version 2>&1 | head -1 ;;
            ccache) ccache --version 2>&1 | head -1 ;;
            perl) perl --version 2>&1 | head -2 ;;
            python3) python3 --version 2>&1 ;;
            git) git --version 2>&1 ;;
            flex) flex --version 2>&1 ;;
            bison) bison --version 2>&1 | head -1 ;;
            autoconf) autoconf --version 2>&1 | head -1 ;;
            help2man) help2man --version 2>&1 | head -1 ;;
            gtkwave) gtkwave --version 2>&1 | head -3 ;;
        esac
    else
        echo "NOT FOUND"
        warn "$tool is not installed or not in PATH."
    fi
done

section "6. VERILATOR VERSION CHECK"

VER_VERSION=""
if command -v verilator >/dev/null 2>&1; then
    VER_VERSION="$(verilator --version | awk '{print $2}')"
    echo "Detected Verilator: $VER_VERSION"

    # Modern UVM experiments need a recent Verilator.
    MIN_VERSION="5.030"

    if [[ "$(printf '%s\n' "$MIN_VERSION" "$VER_VERSION" |
        sort -V | head -1)" == "$MIN_VERSION" ]]; then
        pass "Verilator meets the minimum version check ($MIN_VERSION)."
    else
        warn "Verilator is older than the recommended minimum $MIN_VERSION."
        echo
        echo "Recommended source-build commands:"
        cat <<'COMMANDS'
sudo apt update
sudo apt install git help2man perl python3 make autoconf g++ flex bison ccache
git clone https://github.com/verilator/verilator.git ~/verilator
cd ~/verilator
autoconf
./configure --prefix="$HOME/.local"
make -j"$(nproc)"
make install
export PATH="$HOME/.local/bin:$PATH"
verilator --version
COMMANDS
        echo
        echo "NOTE: The commands above are suggestions, not executed."
        echo "sudo is needed only for installing Ubuntu packages."
        echo "The source build can be installed in HOME without sudo."

        if ask "Build a newer Verilator from source now?"; then
            if ! command -v git >/dev/null 2>&1 ||
               ! command -v autoconf >/dev/null 2>&1; then
                fail "Cannot build Verilator: git or autoconf missing."
            else
                VDIR="$HOME/verilator"
                if [[ -d "$VDIR/.git" ]]; then
                    echo "Existing repository found: $VDIR"
                    git -C "$VDIR" pull
                else
                    git clone https://github.com/verilator/verilator.git "$VDIR"
                fi

                if [[ -d "$VDIR" ]]; then
                    (
                        cd "$VDIR" &&
                        autoconf &&
                        ./configure --prefix="$HOME/.local" &&
                        make -j"$(nproc)" &&
                        make install
                    )
                    if [[ -x "$HOME/.local/bin/verilator" ]]; then
                        export PATH="$HOME/.local/bin:$PATH"
                        pass "New Verilator installed locally."
                        verilator --version
                    else
                        fail "Verilator source build failed."
                    fi
                else
                    fail "Verilator source download failed."
                fi
            fi
        else
            warn "Verilator upgrade skipped by user."
        fi
    fi
else
    fail "Verilator not found. No probes can run."
fi

section "7. SYSTEMVERILOG FEATURE PROBES"

if ! command -v verilator >/dev/null 2>&1; then
    warn "Skipping all feature probes."
else

probe() {
    local name="$1"
    local source="$2"
    local top="${3:-probe_top}"
    local extra="${4:-}"

    local dir="$TMP/$name"
    mkdir -p "$dir"
    printf '%s\n' "$source" > "$dir/probe.sv"

    echo
    echo ">>> PROBE: $name"

    local -a flags=(--binary --timing -Wno-fatal --top-module "$top")
    if [[ "$extra" == *"--trace"* ]]; then
        flags+=(--trace)
    fi
    if [[ "$extra" == *"--assert"* ]]; then
        flags+=(--assert)
    fi

    if verilator "${flags[@]}" "$dir/probe.sv" \
        --Mdir "$dir/obj_dir" >"$dir/build.log" 2>&1; then

        if [[ -x "$dir/obj_dir/V$top" ]]; then
            if "$dir/obj_dir/V$top" >"$dir/run.log" 2>&1; then
                pass "$name: compile and run successful."
                cat "$dir/run.log"
            else
                fail "$name: executable failed."
                cat "$dir/run.log"
            fi
        else
            fail "$name: executable not generated."
        fi
    else
        fail "$name: compilation failed."
        tail -35 "$dir/build.log"
    fi
}

probe classes '
class base_class;
  int x;
  function new(); x=5; endfunction
endclass
class derived_class extends base_class;
  int y;
  function new(); super.new(); y=10; endfunction
endclass
module probe_top;
  initial begin
    derived_class d=new();
    if(d.x==5 && d.y==10) $display("CLASS_PASS");
    else $fatal(1,"CLASS_FAIL");
    $finish;
  end
endmodule
'

probe virtual_interfaces '
interface test_if(input bit clk);
  logic data;
endinterface
module probe_top;
  bit clk=0;
  always #5 clk=~clk;
  test_if intf(clk);
  class driver;
    virtual test_if vif;
    task run();
      @(posedge vif.clk);
      vif.data=1;
    endtask
  endclass
  initial begin
    driver d=new();
    d.vif=intf;
    fork d.run(); join
    if(intf.data) $display("VIF_PASS");
    else $fatal(1,"VIF_FAIL");
    $finish;
  end
endmodule
'

probe queues '
module probe_top;
  int q[$];
  initial begin
    q.push_back(10);
    q.push_back(20);
    if(q.size()==2 && q.pop_front()==10)
      $display("QUEUE_PASS");
    else $fatal(1,"QUEUE_FAIL");
    $finish;
  end
endmodule
'

probe mailboxes '
module probe_top;
  mailbox mb=new();
  initial begin
    mb.put(42);
    begin
      int x;
      mb.get(x);
      if(x==42) $display("MAILBOX_PASS");
      else $fatal(1,"MAILBOX_FAIL");
    end
    $finish;
  end
endmodule
'

probe randomize_constraints '
class packet;
  rand bit [7:0] data;
  constraint valid_data { data inside {[10:100]}; }
endclass
module probe_top;
  initial begin
    packet p=new();
    if(!p.randomize()) $fatal(1,"RANDOMIZE_RETURN_FAIL");
    if(p.data<10 || p.data>100) $fatal(1,"CONSTRAINT_FAIL");
    $display("RANDOMIZE_PASS data=%0d",p.data);
    $finish;
  end
endmodule
'

probe urandom_seed '
module probe_top;
  integer seed;
  integer value;
  initial begin
    seed=1;
    if($value$plusargs("SEED=%d",seed))
      $display("SEED=%0d",seed);
    value=$urandom(seed);
    $display("URANDOM_PASS value=%0d",value);
    $finish;
  end
endmodule
'

probe class_timing '
module probe_top;
  bit clk=0;
  always #5 clk=~clk;
  class timing_class;
    task run();
      #2;
      @(posedge clk);
      $display("CLASS_TIMING_PASS");
    endtask
  endclass
  initial begin
    timing_class t=new();
    t.run();
    $finish;
  end
endmodule
'

probe fork_join '
module probe_top;
  initial begin
    fork
      begin #2; $display("FORK_A"); end
      begin #3; $display("FORK_B"); end
    join
    $display("FORK_JOIN_PASS");
    $finish;
  end
endmodule
'

probe covergroups '
module probe_top;
  bit [1:0] sample_value;
  covergroup cg;
    coverpoint sample_value;
  endgroup
  initial begin
    cg c=new();
    sample_value=1;
    c.sample();
    $display("COVERGROUP_PASS coverage=%0.2f",c.get_coverage());
    $finish;
  end
endmodule
'

probe sva_assertions '
module probe_top;
  bit clk=0;
  bit a=0;
  always #5 clk=~clk;
  property p;
    @(posedge clk) a |-> a;
  endproperty
  assert property(p);
  initial begin
    #2 a=1;
    #15 a=0;
    #10 $display("SVA_PASS");
    $finish;
  end
endmodule
' probe_top "--assert"

probe error_fatal '
module probe_top;
  initial begin
    $error("ERROR_FUNCTION_TEST");
    $display("ERROR_PASS");
    $finish;
  end
endmodule
'

probe plusargs '
module probe_top;
  integer x;
  initial begin
    if(!$value$plusargs("VALUE=%d",x))
      $fatal(1,"PLUSARG_MISSING");
    $display("PLUSARGS_PASS value=%0d",x);
    $finish;
  end
endmodule
'

probe vcd_trace '
module probe_top;
  reg clk=0;
  always #5 clk=~clk;
  initial begin
    $dumpfile("probe.vcd");
    $dumpvars(0,probe_top);
    #20;
    $display("VCD_TRACE_PASS");
    $finish;
  end
endmodule
' probe_top "--trace"

fi

section "8. ACCELLERA UVM COMPATIBILITY PROBE"

echo "This probe downloads the Accellera UVM reference implementation"
echo "only if you explicitly approve it."

if ask "Download UVM source and attempt a minimal real-UVM simulation?"; then

    UVM_DIR="$HOME/uvm-core"
    if [[ -d "$UVM_DIR/.git" ]]; then
        echo "Existing UVM repository found: $UVM_DIR"
    elif command -v git >/dev/null 2>&1; then
        git clone https://github.com/accellera-official/uvm-core.git "$UVM_DIR"
    else
        fail "Cannot download UVM: git is missing."
    fi

    if [[ -f "$UVM_DIR/src/uvm_pkg.sv" ]]; then
        mkdir -p "$TMP/uvm"
        cat > "$TMP/uvm/uvm_hello.sv" <<'SV'
module probe_top;
  import uvm_pkg::*;
  class hello_test extends uvm_test;
    `uvm_component_utils(hello_test)
    function new(string name="hello_test", uvm_component parent=null);
      super.new(name,parent);
    endfunction
    task run_phase(uvm_phase phase);
      phase.raise_objection(this);
      `uvm_info("UVM_HELLO","REAL UVM TEST RUNNING",UVM_LOW)
      phase.drop_objection(this);
    endtask
  endclass
  initial run_test("hello_test");
endmodule
SV

        echo "UVM source: $UVM_DIR/src/uvm_pkg.sv"
        echo "Attempting UVM compilation..."

        if verilator --binary --timing -Wno-fatal \
            --top-module probe_top \
            +incdir+"$UVM_DIR/src" \
            "$UVM_DIR/src/uvm_pkg.sv" \
            "$TMP/uvm/uvm_hello.sv" \
            --Mdir "$TMP/uvm/obj_dir" \
            >"$TMP/uvm/build.log" 2>&1; then

            echo "UVM compilation PASS."
            if [[ -x "$TMP/uvm/obj_dir/Vprobe_top" ]]; then
                if "$TMP/uvm/obj_dir/Vprobe_top" \
                    >"$TMP/uvm/run.log" 2>&1; then
                    if grep -q "REAL UVM TEST RUNNING" "$TMP/uvm/run.log"; then
                        pass "Real UVM compile, run_phase and run_test successful."
                    else
                        fail "UVM executable ran but expected UVM message was absent."
                    fi
                    cat "$TMP/uvm/run.log"
                else
                    fail "UVM executable failed at runtime."
                    cat "$TMP/uvm/run.log"
                fi
            else
                fail "UVM executable was not generated."
            fi
        else
            fail "Real UVM compilation failed."
            echo "Last 60 lines of compiler output:"
            tail -60 "$TMP/uvm/build.log"
        fi
    else
        fail "UVM source unavailable or clone failed."
    fi
else
    warn "UVM download and compilation skipped."
fi

section "9. WAVEFORM AND GTKWave SMOKE TEST"

mkdir -p "$TMP/wave"
cat > "$TMP/wave/wave.sv" <<'SV'
module wave_top;
  reg clk=0;
  reg [7:0] data=0;
  always #5 clk=~clk;
  initial begin
    $dumpfile("smoke.vcd");
    $dumpvars(0,wave_top);
    repeat(8) begin
      @(posedge clk);
      data=data+1;
    end
    $finish;
  end
endmodule
SV

if command -v verilator >/dev/null 2>&1; then
    if verilator --binary --timing --trace -Wno-fatal \
        --top-module wave_top "$TMP/wave/wave.sv" \
        --Mdir "$TMP/wave/obj_dir" \
        >"$TMP/wave/build.log" 2>&1; then

        (
            cd "$TMP/wave"
            ./obj_dir/Vwave_top
        ) >"$TMP/wave/run.log" 2>&1

        if [[ -s "$TMP/wave/smoke.vcd" ]]; then
            pass "Verilator waveform generation successful."
            echo "VCD generated: $TMP/wave/smoke.vcd"
        else
            fail "VCD waveform was not generated."
        fi
    else
        fail "Waveform smoke-test compilation failed."
        tail -30 "$TMP/wave/build.log"
    fi
fi

if command -v gtkwave >/dev/null 2>&1; then
    if [[ -s "$TMP/wave/smoke.vcd" ]]; then
        if [[ -n "${DISPLAY:-}" || -n "${WAYLAND_DISPLAY:-}" ]]; then
            echo "Attempting to launch GTKWave for 5 seconds."
            timeout 5s gtkwave "$TMP/wave/smoke.vcd" \
                >"$TMP/wave/gtkwave.log" 2>&1
            RC=$?
            if [[ $RC -eq 124 || $RC -eq 0 ]]; then
                pass "GTKWave launch attempted successfully."
            else
                warn "GTKWave returned exit code $RC."
                cat "$TMP/wave/gtkwave.log"
            fi
        else
            warn "GTKWave installed, but no graphical display is available."
        fi
    fi
else
    warn "GTKWave is not installed."
fi

section "10. PROJECT FILE TREE"

echo "Project root: $PROJECT_ROOT"
find "$PROJECT_ROOT" -maxdepth 4 \
    -not -path '*/.git/*' \
    -not -path '*/obj_dir/*' \
    -not -path '*/node_modules/*' \
    -type f -print 2>/dev/null | sort

echo
echo "Additional uploaded RTL directory: /mnt/data"
if [[ -d /mnt/data ]]; then
    find /mnt/data -maxdepth 2 -type f \
        \( -name '*.v' -o -name '*.sv' \) -print 2>/dev/null
fi

section "11. RTL MODULES, PORTS AND LINE COUNTS"

RTL_FILES=()

while IFS= read -r -d '' file; do
    RTL_FILES+=("$file")
done < <(
    find "$PROJECT_ROOT" -type f \
        \( -name '*.v' -o -name '*.sv' \) \
        -not -path '*/.git/*' \
        -not -path '*/obj_dir/*' \
        -print0 2>/dev/null
)

if [[ -d /mnt/data ]]; then
    while IFS= read -r -d '' file; do
        RTL_FILES+=("$file")
    done < <(
        find /mnt/data -maxdepth 2 -type f \
            \( -name '*.v' -o -name '*.sv' \) -print0 2>/dev/null
    )
fi

# Remove duplicate paths.
mapfile -t RTL_FILES < <(printf '%s\n' "${RTL_FILES[@]}" | sort -u)

if [[ ${#RTL_FILES[@]} -eq 0 ]]; then
    warn "No Verilog/SystemVerilog source files found."
else
    for file in "${RTL_FILES[@]}"; do
        echo
        echo "============================================================"
        echo "FILE: $file"
        echo "LINES: $(wc -l < "$file")"
        echo "============================================================"

        echo "MODULE DECLARATIONS:"
        grep -nE '^[[:space:]]*module[[:space:]]+' "$file" || true

        echo
        echo "PORT / SIGNAL DECLARATIONS:"
        grep -nE '^[[:space:]]*(input|output|inout|parameter|localparam)[[:space:]]|^[[:space:]]*(input|output|inout)[[:space:]]+(wire|reg|logic)' \
            "$file" || true

        echo
        echo "MODULE HEADER CONTEXT:"
        awk '
          /^[[:space:]]*module[[:space:]]/ { show=1; count=0 }
          show { print; count++ }
          show && (count>=35 || /;[[:space:]]*$/) { show=0 }
        ' "$file"
    done

    echo
    echo "LIKELY TOP MODULE CANDIDATES:"
    grep -hE '^[[:space:]]*module[[:space:]]+' \
        "${RTL_FILES[@]}" |
        sed -E 's/^[[:space:]]*module[[:space:]]+([^ #(]+).*/\1/' |
        sort -u
    echo "NOTE: Top-module selection requires checking module instantiations."
fi

section "12. VERILATOR RTL LINT"

if ! command -v verilator >/dev/null 2>&1; then
    warn "Cannot lint: Verilator missing."
elif [[ ${#RTL_FILES[@]} -eq 0 ]]; then
    warn "Cannot lint: no RTL files found."
else
    echo "Running verilator --lint-only -Wall."
    echo "This first pass does not guess the top-module name."

    if verilator --lint-only -Wall -Wno-fatal \
        "${RTL_FILES[@]}" >"$TMP/lint.log" 2>&1; then
        pass "RTL lint command completed."
    else
        fail "RTL lint reported errors."
    fi

    cat "$TMP/lint.log"
fi

section "13. FINAL PASS / FAIL / WARN SUMMARY"

echo
printf '%-25s %s\n' "RESULT" "COUNT"
printf '%-25s %s\n' "PASS" "$PASS"
printf '%-25s %s\n' "FAIL" "$FAIL"
printf '%-25s %s\n' "WARN" "$WARN"

echo
echo "============================================================"
echo " ENVIRONMENT CHECK COMPLETE"
echo " Report: $LOG"
echo " Timestamp: $STAMP"
echo "============================================================"
echo
echo "IMPORTANT:"
echo "1. Review all FAIL and WARN entries."
echo "2. Send the complete verif_env_report.log to ChatGPT."
echo "3. Do not start installing random UVM packages."
echo "4. Do not modify the original RTL before design inspection."

