# IBM i PASE – Installazione Rust e porting delle librerie TUI Ratatui e Crossterm

**Baseline:** 29 dicembre 2026 · **Stato:** sperimentale, validata su IBM i 7.5 · **Progetto:** DT-IDE / Rust IBM i PASE Compatibility Kit

## 1. Obiettivo

Realizzare un ambiente di sviluppo nativo PASE per sorgenti IFS RPGLE, SQLRPGLE, DDS e CLLE, ispirato a Turbo Pascal. Il laboratorio verifica la toolchain Rust, la gestione dei buffer Unicode, il terminale e il rendering. Il prototipo non è ancora un editor operativo.

## 2. Ambiente e prerequisiti

IBM i 7.5, POWER 64 bit big endian, Bash 5.2, PuTTY, Rust/Cargo 1.94.1, LLVM/Clang 21.1.8, OpenSSL 3.5.10. I test originali sono stati effettuati con UID 0; per riprodurli utilizzare un profilo non privilegiato con home scrivibile. Cargo può eseguire codice di terze parti durante la build.

La guida di Richard Schoen ([installazione Rust](https://github.com/richardschoen/howtostuff/blob/master/install_rust_ibmi.md)) indica le PTF libcxx1 SJ08142 e MJ12216 per 7.5, SJ08143 e MJ12217 per 7.6. Nel laboratorio 7.5 le PTF erano dichiarate installate; 7.6 non è stato collaudato. Verificare prerequisiti e supersedence prima dell'installazione.

Repository utilizzato, `/QOpenSys/etc/yum/repos.d/ibmi-base-7.5.repo`:

```ini
[ibmi-base-7.5]
name=IBM i base 7.5
baseurl=https://public.dhe.ibm.com/software/ibmi/products/pase/rpms/repo-base-7.5
enabled=1
gpgcheck=0
```

La configurazione storica disabilita la verifica GPG: valutare la policy aziendale prima di adottarla. Installazione amministrativa indicativa (verificare le versioni disponibili, evitare aggiornamenti indiscriminati):

```bash
yum install rust cargo rust-src clang21 gzip git curl tar ca-certificates
rustc -vV
cargo -Vv
clang-21 --version
rustc --print cfg
```

Target effettivo `powerpc64-ibm-os400-pase`, `target_os="os400"`, `target_env="pase"`, `target_family="unix"`, puntatori 64 bit. `std::env::consts::OS` nel test restituiva `aix`; non usare questo valore per dedurre le condizioni cfg. `getconf LONG_BIT` restituiva 32 per l'utility nativa, mentre `file` confermava eseguibili Rust XCOFF 64 bit. Nessun override di OBJECT_MODE, CC, CXX o LIBPATH necessario nei test.

## 3. Baseline delle dipendenze

| Componente | Versione | Provenienza |
|---|---|---|
| libc | 0.2.189 | IBM |
| errno | 0.3.14 | IBM |
| Mio | 1.1.1 | IBM |
| Rustix | 1.1.4 | IBM + patch locale |
| signal-hook | 0.3.18 | patch locale |
| Crossterm | 0.29.0 | crates.io, feature use-dev-tty |
| Ratatui | 0.30.2 | crates.io, feature crossterm_0_29 |
| Ropey | 1.6.1 | crates.io |
| unicode-width | 0.2.3 | crates.io |

## 4. Recupero dei sorgenti IBM

Il primo `cargo check` di Crossterm falliva con libc 0.2.192: `unresolved import unistd`. La crate upstream non contemplava il target os400/pase. Il Cargo.lock della standard library IBM indicava libc 0.2.189 e un override locale in `crate-patches`, non distribuito dal pacchetto rust-src.

Il source RPM ufficiale contiene le crate e le patch necessarie. SHA-256 registrato sul sistema di origine:

```text
09db6849867402d3e2d8dfecb98d46788f8d4ed1607386c8e722fadb54e863f3
```

```bash
BASE=https://public.dhe.ibm.com/software/ibmi/products/pase/rpms/repo-base-7.5
mkdir -p ibm-source
cd ibm-source
curl -fLO "$BASE/src/rust-1.94.1-1.src.rpm"
rpm -K rust-1.94.1-1.src.rpm
TOPDIR="$PWD/rpmbuild"
mkdir -p "$TOPDIR"/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}
rpm -ivh --define "_topdir $TOPDIR" \
  --define "_sourcedir $TOPDIR/SOURCES" \
  --define "_specdir $TOPDIR/SPECS" rust-1.94.1-1.src.rpm
```

L'estrazione con rpm2cpio e cpio nativo falliva per il formato newc (070701). L'installazione isolata del source RPM tramite rpm ha risolto il problema. Gli avvisi relativi all'utente jenkins erano non bloccanti. È stato necessario installare gzip per estrarre le crate.

## 5. Preparazione del Compatibility Kit

Estrarre il pacchetto del kit in una directory nuova. Lo script `scripts/prepare-crates.sh` scarica e verifica il digest del source RPM, estrae le quattro crate IBM e signal-hook, applica le patch IBM e le due patch locali. Non installa RPM binari né sovrascrive una directory di crate esistente non riconosciuta. La preparazione e la build sono state ripetute con successo secondo il resoconto dell’operatore, in una directory indipendente con UID 122.

```bash
bash scripts/prepare-crates.sh
bash scripts/run-tests.sh
```

I manifest e i lockfile definitivi sono conservati. Usare `cargo build --locked` e non aggiornare le dipendenze durante il collaudo. Il percorso relativo `../ibm-compat-1.94.1/crate-patches` è intenzionale.

```toml
[dependencies]
ratatui = { version = "=0.30.2", default-features = false, features = ["crossterm_0_29"] }
crossterm = { version = "=0.29.0", features = ["use-dev-tty"] }

[patch.crates-io]
libc = { path = "../ibm-compat-1.94.1/crate-patches/libc-0.2.189" }
errno = { path = "../ibm-compat-1.94.1/crate-patches/errno-0.3.14" }
mio = { path = "../ibm-compat-1.94.1/crate-patches/mio-1.1.1" }
rustix = { path = "../ibm-compat-1.94.1/crate-patches/rustix-1.1.4" }
signal-hook = { path = "../ibm-compat-1.94.1/crate-patches/signal-hook-0.3.18" }
```

Non accodare ripetutamente il blocco: nel laboratorio una duplicazione ha causato `duplicate key` e RC101. Il binario precedente rimane disponibile anche quando la nuova build fallisce.

## 6. Patch signal-hook

PASE espone MSG_NONBLOCK (0x4000), non MSG_DONTWAIT. La patch estende il ramo AIX a `target_env = "pase"` in `src/iterator/backend.rs` e `src/low_level/pipe.rs`. Non sostituire con MSG_DONTROUTE. Il test isolato ha ricevuto SIGWINCH ripetutamente. Un tentativo senza override errno ha fallito al linking con `.errno_location` non definito: utilizzare errno IBM 0.3.14.

## 7. Patch Rustix: raw mode

La tastiera raw presentava ritardi di 2–3 secondi. Bash stty, libc read e Rust stdin con stty manuale rispondevano immediatamente. Il test C nativo ha dimostrato che cfmakeraw lasciava VMIN=4 e VTIME=255; su PASE VMIN/VEOF condividono l'indice 4 e VTIME/VEOL l'indice 5. La patch locale imposta VMIN=1 e VTIME=0 dopo cfmakeraw, limitatamente a PASE. Il test successivo ha confermato lettura immediata e ripristino termios.

## 8. Mio e polling

Il backend Mio IBM usa il selector poll generico. Dopo un evento rimuove l'interesse già notificato; SourceFd non effettua automaticamente il reregister. Il test Mio riceveva un solo tasto, mentre il test C poll riceveva tutti i tasti. Aggiungendo reregister esplicito il test Mio ha funzionato. Non è stato modificato Mio oltre alla patch IBM: cambiare globalmente il selector avrebbe potuto alterare le semantiche degli altri consumatori.

Crossterm dispone del backend alternativo `use-dev-tty`, che utilizza poll tramite filedescriptor. Attivandolo si è ottenuta la ricezione continuativa della tastiera senza una terza patch.

## 9. Client SSH e collaudo terminale

Con MSYS2 UCRT64 alcune sequenze ANSI venivano interpretate come ESC separato e caratteri successivi; gli eventi risultavano distanziati di circa 23–31 ms. F11 non arrivava e il resize poteva chiudere la sessione con `poll: No error`, anche nel test Bash. Con PuTTY tutti gli 11 gruppi di test sono passati: F1–F12, Home/End, PgUp/PgDn, Insert/Delete, Alt, editing keys, resize, ESC e Ctrl+Q. Non è stata introdotta alcuna patch per il timeout ESC. La causa esatta nell'ambiente MSYS2 resta aperta.

## 10. Test e risultati

| Test | Risultato osservato |
|---|---|
| Hello World | XCOFF 64 bit, release 980K, runtime 70 ms |
| Ropey / Unicode | Inserimento e iterazione OK; esempio 38 byte, 24 caratteri, 27 colonne |
| libc | PID, UID, termios 32 byte, winsize 8 byte, ioctl TIOCGWINSZ OK |
| C cfmakeraw | VMIN/VTIME invariati, diagnosi confermata |
| C poll / Mio reregister | Lettura ripetuta OK |
| signal-hook | SIGWINCH OK; terminazione SIGINT isolata non confermata |
| Crossterm / PuTTY | 11/11 gruppi PASS |
| Ratatui senza backend | cargo check 57,613 s, RC0 |
| Ratatui TestBackend | build 24,268 s, runtime 50 ms, RC0, debug 8,3 MB |
| Ratatui + Crossterm | cargo check 23,978 s, RC0 |
| DT-IDE PoC | Schermata reale, F8, resize e tasti confermati anche con UID 122 |

Tempi osservati, non benchmark statistici. Warning noti: hints.mostly-unused in Rustix e lifetime elisa in signal-hook; non eseguire cargo fix automaticamente.

## 11. Ripetizione dei test interattivi

Il kit conserva i sorgenti finali e le varianti diagnostiche. `libc_test/src/main.rs` è il test stdin; `main.rs.original` è il test ABI. `mio_test/src/main.rs.baseline` è la variante senza reregister. `ratatui_test/src/main.rs.test-backend` è il rendering in memoria. Per ripetere una variante, copiare il progetto in un laboratorio separato mantenendo i percorsi relativi, sostituire main.rs senza preservare il timestamp e compilare. Non sovrascrivere la baseline.

Per i test stdin e Mio usare `stty -icanon -echo min 1 time 0` e ripristinare il terminale tramite trap. Per il logger Crossterm usare PuTTY e Ctrl+Q per uscire. Per signal_test ridimensionare e provare Ctrl+C. I test C si compilano con `clang-21 -Wall -Wextra -O2` e il rispettivo file .c. Non eseguire i test interattivi in batch senza TTY.

## 12. DT-IDE: primo prototipo

```mermaid
flowchart TD
  A[DT-IDE] --> B[Ratatui 0.30.2]
  B --> C[Crossterm 0.29.0 use-dev-tty]
  C --> D[Compatibility Kit: patch IBM e locali]
  D --> E[IBM i PASE POWER64]
  E --> F[PuTTY SSH]
```

```bash
bash scripts/prepare-crates.sh
cd ratatui_test
cargo build --locked && ./target/debug/ratatui_test
```

F10, ESC o Ctrl+C per uscire. Menu, numerazione, colori, cursore, messaggi e tasti funzione dimostrativi. Il sorgente RPGLE è incorporato e in sola lettura. Non sono presenti editing, salvataggio, compilazione ILE, debugger o designer DDS. La larghezza Unicode del cursore non è ancora gestita completamente.

![DT-IDE su IBM i PASE](dt-ide-poc.webp)

Per Wiki.js caricare lo screenshot separatamente e adattare il percorso dell'immagine. Lo screenshot distribuito è ritagliato per escludere il titolo della finestra.

## 13. Limiti e prossimi passi

- Riproduzione con UID non root completata sullo stesso sistema; ripetere su un secondo IBM i 7.5 e verificare 7.6.
- Il collaudo interattivo del PoC con il secondo profilo ha confermato i tasti e il resize; non è disponibile un log dettagliato di ogni singolo evento.
- Valutare EdTUI e altri editor integrabili, senza reinventare il buffer di editing.
- Separare le release del kit e di DT-IDE; verificare licenze prima della pubblicazione GitHub o proposta upstream.
- Conservare i lockfile e aggiornare le patch solo dopo test di regressione.

## 14. Provenienza e integrità

Documento ricostruito dai risultati della sessione del 29 dicembre 2026 e dall'archivio del laboratorio. I due diff locali sono stati verificati rispetto ai digest registrati nell'inventario. I sorgenti IBM non sono inclusi nei pacchetti; il source RPM viene recuperato dal repository ufficiale. Dopo il consolidamento, l’operatore ha riferito esito positivo della riproduzione del kit con UID 122 sullo stesso sistema. Non è stata effettuata alcuna modifica al sistema originale.
