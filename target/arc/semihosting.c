#include "qemu/osdep.h"
#include "cpu.h"
#include "qemu/log.h"
#include "semihosting/syscalls.h"
#include "semihosting/semihost.h"
#include "gdbstub/syscalls.h"
#include "exec/cpu-common.h"
#include "exec/gdbstub.h"

enum {
    TARGET_SYS_exit  = 1,
    TARGET_SYS_read  = 3,
    TARGET_SYS_write = 4,
    TARGET_SYS_open  = 5,
    TARGET_SYS_close = 6,
    TARGET_SYS_unlink = 10,
    TARGET_SYS_lseek = 19,
    TARGET_SYS_stat = 106,
    TARGET_SYS_fstat = 108,
    TARGET_SYS_errno = 2000
};

/*
 * errno values of the guest from sys/errno.h of Picolibc
 */
enum {
    TARGET_EPERM = 1,
    TARGET_ENOENT = 2,
    TARGET_ESRCH = 3,
    TARGET_EINTR = 4,
    TARGET_EIO = 5,
    TARGET_ENXIO = 6,
    TARGET_E2BIG = 7,
    TARGET_ENOEXEC = 8,
    TARGET_EBADF = 9,
    TARGET_ECHILD = 10,
    TARGET_EAGAIN = 11,
    TARGET_ENOMEM = 12,
    TARGET_EACCES = 13,
    TARGET_EFAULT = 14,
    TARGET_ENOTBLK = 15,
    TARGET_EBUSY = 16,
    TARGET_EEXIST = 17,
    TARGET_EXDEV = 18,
    TARGET_ENODEV = 19,
    TARGET_ENOTDIR = 20,
    TARGET_EISDIR = 21,
    TARGET_EINVAL = 22,
    TARGET_ENFILE = 23,
    TARGET_EMFILE = 24,
    TARGET_ENOTTY = 25,
    TARGET_ETXTBSY = 26,
    TARGET_EFBIG = 27,
    TARGET_ENOSPC = 28,
    TARGET_ESPIPE = 29,
    TARGET_EROFS = 30,
    TARGET_EMLINK = 31,
    TARGET_EPIPE = 32,
    TARGET_EDOM = 33,
    TARGET_ERANGE = 34,
    TARGET_ENOMSG = 35,
    TARGET_EIDRM = 36,
    TARGET_ECHRNG = 37,
    TARGET_EL2NSYNC = 38,
    TARGET_EL3HLT = 39,
    TARGET_EL3RST = 40,
    TARGET_ELNRNG = 41,
    TARGET_EUNATCH = 42,
    TARGET_ENOCSI = 43,
    TARGET_EL2HLT = 44,
    TARGET_EDEADLK = 45,
    TARGET_ENOLCK = 46,
    TARGET_EBADE = 50,
    TARGET_EBADR = 51,
    TARGET_EXFULL = 52,
    TARGET_ENOANO = 53,
    TARGET_EBADRQC = 54,
    TARGET_EBADSLT = 55,
    TARGET_EDEADLOCK = 56,
    TARGET_EBFONT = 57,
    TARGET_ENOSTR = 60,
    TARGET_ENODATA = 61,
    TARGET_ETIME = 62,
    TARGET_ENOSR = 63,
    TARGET_ENONET = 64,
    TARGET_ENOPKG = 65,
    TARGET_EREMOTE = 66,
    TARGET_ENOLINK = 67,
    TARGET_EADV = 68,
    TARGET_ESRMNT = 69,
    TARGET_ECOMM = 70,
    TARGET_EPROTO = 71,
    TARGET_EMULTIHOP = 74,
    TARGET_ELBIN = 75,
    TARGET_EDOTDOT = 76,
    TARGET_EBADMSG = 77,
    TARGET_EFTYPE = 79,
    TARGET_ENOTUNIQ = 80,
    TARGET_EBADFD = 81,
    TARGET_EREMCHG = 82,
    TARGET_ELIBACC = 83,
    TARGET_ELIBBAD = 84,
    TARGET_ELIBSCN = 85,
    TARGET_ELIBMAX = 86,
    TARGET_ELIBEXEC = 87,
    TARGET_ENOSYS = 88,
    TARGET_ENOTEMPTY = 90,
    TARGET_ENAMETOOLONG = 91,
    TARGET_ELOOP = 92,
    TARGET_EOPNOTSUPP = 95,
    TARGET_EPFNOSUPPORT = 96,
    TARGET_ECONNRESET = 104,
    TARGET_ENOBUFS = 105,
    TARGET_EAFNOSUPPORT = 106,
    TARGET_EPROTOTYPE = 107,
    TARGET_ENOTSOCK = 108,
    TARGET_ENOPROTOOPT = 109,
    TARGET_ESHUTDOWN = 110,
    TARGET_ECONNREFUSED = 111,
    TARGET_EADDRINUSE = 112,
    TARGET_ECONNABORTED = 113,
    TARGET_ENETUNREACH = 114,
    TARGET_ENETDOWN = 115,
    TARGET_ETIMEDOUT = 116,
    TARGET_EHOSTDOWN = 117,
    TARGET_EHOSTUNREACH = 118,
    TARGET_EINPROGRESS = 119,
    TARGET_EALREADY = 120,
    TARGET_EDESTADDRREQ = 121,
    TARGET_EMSGSIZE = 122,
    TARGET_EPROTONOSUPPORT = 123,
    TARGET_ESOCKTNOSUPPORT = 124,
    TARGET_EADDRNOTAVAIL = 125,
    TARGET_ENETRESET = 126,
    TARGET_EISCONN = 127,
    TARGET_ENOTCONN = 128,
    TARGET_ETOOMANYREFS = 129,
    TARGET_EPROCLIM = 130,
    TARGET_EUSERS = 131,
    TARGET_EDQUOT = 132,
    TARGET_ESTALE = 133,
    TARGET_ENOTSUP = 134,
    TARGET_ENOMEDIUM = 135,
    TARGET_EILSEQ = 138,
    TARGET_EOVERFLOW = 139,
    TARGET_ECANCELED = 140,
    TARGET_ENOTRECOVERABLE = 141,
    TARGET_EOWNERDEAD = 142,
    TARGET_ESTRPIPE = 143,
    TARGET_EHWPOISON = 144,
    TARGET_EISNAM = 145,
    TARGET_EKEYEXPIRED = 146,
    TARGET_EKEYREJECTED = 147,
    TARGET_EKEYREVOKED = 148,
};

/*
 * QEMU errno to guest errno match
 */
static const struct {
    int host;
    int guest;
} arc_errno_map[] = {
#ifdef EPERM
    { EPERM, TARGET_EPERM },
#endif
#ifdef ENOENT
    { ENOENT, TARGET_ENOENT },
#endif
#ifdef ESRCH
    { ESRCH, TARGET_ESRCH },
#endif
#ifdef EINTR
    { EINTR, TARGET_EINTR },
#endif
#ifdef EIO
    { EIO, TARGET_EIO },
#endif
#ifdef ENXIO
    { ENXIO, TARGET_ENXIO },
#endif
#ifdef E2BIG
    { E2BIG, TARGET_E2BIG },
#endif
#ifdef ENOEXEC
    { ENOEXEC, TARGET_ENOEXEC },
#endif
#ifdef EBADF
    { EBADF, TARGET_EBADF },
#endif
#ifdef ECHILD
    { ECHILD, TARGET_ECHILD },
#endif
#ifdef EAGAIN
    { EAGAIN, TARGET_EAGAIN },
#endif
#ifdef ENOMEM
    { ENOMEM, TARGET_ENOMEM },
#endif
#ifdef EACCES
    { EACCES, TARGET_EACCES },
#endif
#ifdef EFAULT
    { EFAULT, TARGET_EFAULT },
#endif
#ifdef ENOTBLK
    { ENOTBLK, TARGET_ENOTBLK },
#endif
#ifdef EBUSY
    { EBUSY, TARGET_EBUSY },
#endif
#ifdef EEXIST
    { EEXIST, TARGET_EEXIST },
#endif
#ifdef EXDEV
    { EXDEV, TARGET_EXDEV },
#endif
#ifdef ENODEV
    { ENODEV, TARGET_ENODEV },
#endif
#ifdef ENOTDIR
    { ENOTDIR, TARGET_ENOTDIR },
#endif
#ifdef EISDIR
    { EISDIR, TARGET_EISDIR },
#endif
#ifdef EINVAL
    { EINVAL, TARGET_EINVAL },
#endif
#ifdef ENFILE
    { ENFILE, TARGET_ENFILE },
#endif
#ifdef EMFILE
    { EMFILE, TARGET_EMFILE },
#endif
#ifdef ENOTTY
    { ENOTTY, TARGET_ENOTTY },
#endif
#ifdef ETXTBSY
    { ETXTBSY, TARGET_ETXTBSY },
#endif
#ifdef EFBIG
    { EFBIG, TARGET_EFBIG },
#endif
#ifdef ENOSPC
    { ENOSPC, TARGET_ENOSPC },
#endif
#ifdef ESPIPE
    { ESPIPE, TARGET_ESPIPE },
#endif
#ifdef EROFS
    { EROFS, TARGET_EROFS },
#endif
#ifdef EMLINK
    { EMLINK, TARGET_EMLINK },
#endif
#ifdef EPIPE
    { EPIPE, TARGET_EPIPE },
#endif
#ifdef EDOM
    { EDOM, TARGET_EDOM },
#endif
#ifdef ERANGE
    { ERANGE, TARGET_ERANGE },
#endif
#ifdef ENOMSG
    { ENOMSG, TARGET_ENOMSG },
#endif
#ifdef EIDRM
    { EIDRM, TARGET_EIDRM },
#endif
#ifdef ECHRNG
    { ECHRNG, TARGET_ECHRNG },
#endif
#ifdef EL2NSYNC
    { EL2NSYNC, TARGET_EL2NSYNC },
#endif
#ifdef EL3HLT
    { EL3HLT, TARGET_EL3HLT },
#endif
#ifdef EL3RST
    { EL3RST, TARGET_EL3RST },
#endif
#ifdef ELNRNG
    { ELNRNG, TARGET_ELNRNG },
#endif
#ifdef EUNATCH
    { EUNATCH, TARGET_EUNATCH },
#endif
#ifdef ENOCSI
    { ENOCSI, TARGET_ENOCSI },
#endif
#ifdef EL2HLT
    { EL2HLT, TARGET_EL2HLT },
#endif
#ifdef EDEADLK
    { EDEADLK, TARGET_EDEADLK },
#endif
#ifdef ENOLCK
    { ENOLCK, TARGET_ENOLCK },
#endif
#ifdef EBADE
    { EBADE, TARGET_EBADE },
#endif
#ifdef EBADR
    { EBADR, TARGET_EBADR },
#endif
#ifdef EXFULL
    { EXFULL, TARGET_EXFULL },
#endif
#ifdef ENOANO
    { ENOANO, TARGET_ENOANO },
#endif
#ifdef EBADRQC
    { EBADRQC, TARGET_EBADRQC },
#endif
#ifdef EBADSLT
    { EBADSLT, TARGET_EBADSLT },
#endif
#ifdef EDEADLOCK
    { EDEADLOCK, TARGET_EDEADLOCK },
#endif
#ifdef EBFONT
    { EBFONT, TARGET_EBFONT },
#endif
#ifdef ENOSTR
    { ENOSTR, TARGET_ENOSTR },
#endif
#ifdef ENODATA
    { ENODATA, TARGET_ENODATA },
#endif
#ifdef ETIME
    { ETIME, TARGET_ETIME },
#endif
#ifdef ENOSR
    { ENOSR, TARGET_ENOSR },
#endif
#ifdef ENONET
    { ENONET, TARGET_ENONET },
#endif
#ifdef ENOPKG
    { ENOPKG, TARGET_ENOPKG },
#endif
#ifdef EREMOTE
    { EREMOTE, TARGET_EREMOTE },
#endif
#ifdef ENOLINK
    { ENOLINK, TARGET_ENOLINK },
#endif
#ifdef EADV
    { EADV, TARGET_EADV },
#endif
#ifdef ESRMNT
    { ESRMNT, TARGET_ESRMNT },
#endif
#ifdef ECOMM
    { ECOMM, TARGET_ECOMM },
#endif
#ifdef EPROTO
    { EPROTO, TARGET_EPROTO },
#endif
#ifdef EMULTIHOP
    { EMULTIHOP, TARGET_EMULTIHOP },
#endif
#ifdef ELBIN
    { ELBIN, TARGET_ELBIN },
#endif
#ifdef EDOTDOT
    { EDOTDOT, TARGET_EDOTDOT },
#endif
#ifdef EBADMSG
    { EBADMSG, TARGET_EBADMSG },
#endif
#ifdef EFTYPE
    { EFTYPE, TARGET_EFTYPE },
#endif
#ifdef ENOTUNIQ
    { ENOTUNIQ, TARGET_ENOTUNIQ },
#endif
#ifdef EBADFD
    { EBADFD, TARGET_EBADFD },
#endif
#ifdef EREMCHG
    { EREMCHG, TARGET_EREMCHG },
#endif
#ifdef ELIBACC
    { ELIBACC, TARGET_ELIBACC },
#endif
#ifdef ELIBBAD
    { ELIBBAD, TARGET_ELIBBAD },
#endif
#ifdef ELIBSCN
    { ELIBSCN, TARGET_ELIBSCN },
#endif
#ifdef ELIBMAX
    { ELIBMAX, TARGET_ELIBMAX },
#endif
#ifdef ELIBEXEC
    { ELIBEXEC, TARGET_ELIBEXEC },
#endif
#ifdef ENOSYS
    { ENOSYS, TARGET_ENOSYS },
#endif
#ifdef ENOTEMPTY
    { ENOTEMPTY, TARGET_ENOTEMPTY },
#endif
#ifdef ENAMETOOLONG
    { ENAMETOOLONG, TARGET_ENAMETOOLONG },
#endif
#ifdef ELOOP
    { ELOOP, TARGET_ELOOP },
#endif
#ifdef EOPNOTSUPP
    { EOPNOTSUPP, TARGET_EOPNOTSUPP },
#endif
#ifdef EPFNOSUPPORT
    { EPFNOSUPPORT, TARGET_EPFNOSUPPORT },
#endif
#ifdef ECONNRESET
    { ECONNRESET, TARGET_ECONNRESET },
#endif
#ifdef ENOBUFS
    { ENOBUFS, TARGET_ENOBUFS },
#endif
#ifdef EAFNOSUPPORT
    { EAFNOSUPPORT, TARGET_EAFNOSUPPORT },
#endif
#ifdef EPROTOTYPE
    { EPROTOTYPE, TARGET_EPROTOTYPE },
#endif
#ifdef ENOTSOCK
    { ENOTSOCK, TARGET_ENOTSOCK },
#endif
#ifdef ENOPROTOOPT
    { ENOPROTOOPT, TARGET_ENOPROTOOPT },
#endif
#ifdef ESHUTDOWN
    { ESHUTDOWN, TARGET_ESHUTDOWN },
#endif
#ifdef ECONNREFUSED
    { ECONNREFUSED, TARGET_ECONNREFUSED },
#endif
#ifdef EADDRINUSE
    { EADDRINUSE, TARGET_EADDRINUSE },
#endif
#ifdef ECONNABORTED
    { ECONNABORTED, TARGET_ECONNABORTED },
#endif
#ifdef ENETUNREACH
    { ENETUNREACH, TARGET_ENETUNREACH },
#endif
#ifdef ENETDOWN
    { ENETDOWN, TARGET_ENETDOWN },
#endif
#ifdef ETIMEDOUT
    { ETIMEDOUT, TARGET_ETIMEDOUT },
#endif
#ifdef EHOSTDOWN
    { EHOSTDOWN, TARGET_EHOSTDOWN },
#endif
#ifdef EHOSTUNREACH
    { EHOSTUNREACH, TARGET_EHOSTUNREACH },
#endif
#ifdef EINPROGRESS
    { EINPROGRESS, TARGET_EINPROGRESS },
#endif
#ifdef EALREADY
    { EALREADY, TARGET_EALREADY },
#endif
#ifdef EDESTADDRREQ
    { EDESTADDRREQ, TARGET_EDESTADDRREQ },
#endif
#ifdef EMSGSIZE
    { EMSGSIZE, TARGET_EMSGSIZE },
#endif
#ifdef EPROTONOSUPPORT
    { EPROTONOSUPPORT, TARGET_EPROTONOSUPPORT },
#endif
#ifdef ESOCKTNOSUPPORT
    { ESOCKTNOSUPPORT, TARGET_ESOCKTNOSUPPORT },
#endif
#ifdef EADDRNOTAVAIL
    { EADDRNOTAVAIL, TARGET_EADDRNOTAVAIL },
#endif
#ifdef ENETRESET
    { ENETRESET, TARGET_ENETRESET },
#endif
#ifdef EISCONN
    { EISCONN, TARGET_EISCONN },
#endif
#ifdef ENOTCONN
    { ENOTCONN, TARGET_ENOTCONN },
#endif
#ifdef ETOOMANYREFS
    { ETOOMANYREFS, TARGET_ETOOMANYREFS },
#endif
#ifdef EPROCLIM
    { EPROCLIM, TARGET_EPROCLIM },
#endif
#ifdef EUSERS
    { EUSERS, TARGET_EUSERS },
#endif
#ifdef EDQUOT
    { EDQUOT, TARGET_EDQUOT },
#endif
#ifdef ESTALE
    { ESTALE, TARGET_ESTALE },
#endif
#ifdef ENOTSUP
    { ENOTSUP, TARGET_ENOTSUP },
#endif
#ifdef ENOMEDIUM
    { ENOMEDIUM, TARGET_ENOMEDIUM },
#endif
#ifdef EILSEQ
    { EILSEQ, TARGET_EILSEQ },
#endif
#ifdef EOVERFLOW
    { EOVERFLOW, TARGET_EOVERFLOW },
#endif
#ifdef ECANCELED
    { ECANCELED, TARGET_ECANCELED },
#endif
#ifdef ENOTRECOVERABLE
    { ENOTRECOVERABLE, TARGET_ENOTRECOVERABLE },
#endif
#ifdef EOWNERDEAD
    { EOWNERDEAD, TARGET_EOWNERDEAD },
#endif
#ifdef ESTRPIPE
    { ESTRPIPE, TARGET_ESTRPIPE },
#endif
#ifdef EHWPOISON
    { EHWPOISON, TARGET_EHWPOISON },
#endif
#ifdef EISNAM
    { EISNAM, TARGET_EISNAM },
#endif
#ifdef EKEYEXPIRED
    { EKEYEXPIRED, TARGET_EKEYEXPIRED },
#endif
#ifdef EKEYREJECTED
    { EKEYREJECTED, TARGET_EKEYREJECTED },
#endif
#ifdef EKEYREVOKED
    { EKEYREVOKED, TARGET_EKEYREVOKED },
#endif
};

/* Convert the host errno to the one of Picolibc and Newlib */
static int arc_errno_from_host(int host_errno)
{
    if (host_errno == 0) {
        return 0;
    }

    for (size_t i = 0; i < ARRAY_SIZE(arc_errno_map); i++) {
        if (arc_errno_map[i].host == host_errno) {
            return arc_errno_map[i].guest;
        }
    }

    return TARGET_EINVAL;
}

/*
 * Callback invoked by the common semihosting layer once the host syscall
 * completes (immediately for native mode, or after a GDB reply).
 * Write the result back into r0.
 */
static void arc_semi_cb(CPUState *cs, uint64_t ret, int err)
{
    CPUARCState *env = cpu_env(cs);

    if (err) {
        env->semihost_errno = err;
        env->gpr[0] = (target_ulong)-1;
    } else {
        env->gpr[0] = (target_ulong)ret;
    }
}

/*
 * nSIM layout of struct stat
 */
struct arc_stat {
    uint16_t dev;
    uint16_t pad1;
    uint32_t ino;
    uint16_t mode;
    uint16_t nlink;
    uint16_t uid;
    uint16_t gid;
    uint16_t rdev;
    uint16_t pad2;
    uint32_t size;
    uint32_t blksize;
    uint32_t blocks;
    uint32_t atime;
    uint32_t unused1;
    uint32_t mtime;
    uint32_t unused2;
    uint32_t ctime;
    uint32_t unused3;
    uint32_t unused4;
    uint32_t unused5;
};

/*
 * Convert struct gdb_stat to the nSIM layout
 */
static void arc_semi_stat_cb(CPUState *cs, uint64_t ret, int err)
{
    CPUARCState *env = cpu_env(cs);
    vaddr addr = env->semihost_stat_addr;
    struct gdb_stat gs;
    struct arc_stat as = {};

    if (!err && ret == 0) {
        if (cpu_memory_rw_debug(cs, addr, &gs, sizeof(gs), 0)) {
            ret = -1;
            err = EFAULT;
        } else {
            as.dev = cpu_to_le16(be32_to_cpu(gs.gdb_st_dev));
            as.ino = cpu_to_le32(be32_to_cpu(gs.gdb_st_ino));
            as.mode = cpu_to_le16(be32_to_cpu(gs.gdb_st_mode));
            as.nlink = cpu_to_le16(be32_to_cpu(gs.gdb_st_nlink));
            as.uid = cpu_to_le16(be32_to_cpu(gs.gdb_st_uid));
            as.gid = cpu_to_le16(be32_to_cpu(gs.gdb_st_gid));
            as.rdev = cpu_to_le16(be32_to_cpu(gs.gdb_st_rdev));
            as.size = cpu_to_le32(be64_to_cpu(gs.gdb_st_size));
            as.blksize = cpu_to_le32(be64_to_cpu(gs.gdb_st_blksize));
            as.blocks = cpu_to_le32(be64_to_cpu(gs.gdb_st_blocks));
            as.atime = cpu_to_le32(be32_to_cpu(gs.gdb_st_atime));
            as.mtime = cpu_to_le32(be32_to_cpu(gs.gdb_st_mtime));
            as.ctime = cpu_to_le32(be32_to_cpu(gs.gdb_st_ctime));
            if (cpu_memory_rw_debug(cs, addr, &as, sizeof(as),
                                    1)) {
                ret = -1;
                err = EFAULT;
            }
        }
    }
    arc_semi_cb(cs, ret, err);
}

static const char *semihosting_syscall_to_name(int syscall)
{
    switch (syscall) {
    case TARGET_SYS_exit:
        return "exit(code)";
    case TARGET_SYS_read:
        return "read(fd, buf, len)";
    case TARGET_SYS_write:
        return "write(fd, buf, len)";
    case TARGET_SYS_open:
        return "open(fname, fname_len, flags, mode)";
    case TARGET_SYS_close:
        return "close(fd)";
    case TARGET_SYS_unlink:
        return "unlink(fname)";
    case TARGET_SYS_lseek:
        return "lseek(fd, offset, whence)";
    case TARGET_SYS_stat:
        return "stat(fname, addr)";
    case TARGET_SYS_fstat:
        return "fstat(fd, addr)";
    case TARGET_SYS_errno:
        return "errno()";
    default:
        return "<unknown semihosting syscall>";
    }
}

enum {
    ARC_NSIM_O_RDONLY = 0,
    ARC_NSIM_O_WRONLY = 1,
    ARC_NSIM_O_RDWR = 2,
    ARC_NSIM_O_CREAT = 0x0040,
    ARC_NSIM_O_APPEND = 0x0400,
    ARC_NSIM_O_TRUNC = 0x0200,
    ARC_NSIM_O_EXCL = 0x0080
};

static uint32_t nsim_flags_to_gdb_flags(uint32_t nsim_flags)
{
    uint32_t gdb_flags = 0;

    gdb_flags |= (nsim_flags & ARC_NSIM_O_RDONLY) ? GDB_O_RDONLY : 0;
    gdb_flags |= (nsim_flags & ARC_NSIM_O_WRONLY) ? GDB_O_WRONLY : 0;
    gdb_flags |= (nsim_flags & ARC_NSIM_O_RDWR) ? GDB_O_RDWR : 0;
    gdb_flags |= (nsim_flags & ARC_NSIM_O_CREAT) ? GDB_O_CREAT : 0;
    gdb_flags |= (nsim_flags & ARC_NSIM_O_APPEND) ? GDB_O_APPEND : 0;
    gdb_flags |= (nsim_flags & ARC_NSIM_O_TRUNC) ? GDB_O_TRUNC : 0;
    gdb_flags |= (nsim_flags & ARC_NSIM_O_EXCL) ? GDB_O_EXCL : 0;

    return gdb_flags;
}

void do_arc_semihosting(CPUARCState *env)
{
    CPUState *cs = env_cpu(env);
    target_ulong *regs = env->gpr;

    switch (regs[8]) {
    case TARGET_SYS_exit:
        qemu_log_mask(CPU_LOG_INT, "arc: semihosting: exiting through semihosting with exit code " TARGET_FMT_ld "\n", regs[0]);
        gdb_exit(regs[0]);
        exit(regs[0]);
        break;
    case TARGET_SYS_read:
        /* read(fd, buf, len) */
        semihost_sys_read(cs, arc_semi_cb, regs[0], regs[1], regs[2]);
        break;
    case TARGET_SYS_write:
        /* write(fd, buf, len) */
        semihost_sys_write(cs, arc_semi_cb, regs[0], regs[1], regs[2]);
        break;
    case TARGET_SYS_open:
        /* open(fname, fname_len, flags, mode) */
        semihost_sys_open(cs, arc_semi_cb, regs[0], 0, nsim_flags_to_gdb_flags(regs[1]), regs[2]);
        break;
    case TARGET_SYS_close:
        /* close(fd) */
        semihost_sys_close(cs, arc_semi_cb, regs[0]);
        break;
    case TARGET_SYS_unlink:
        /* unlink(fname) */
        semihost_sys_remove(cs, arc_semi_cb, regs[0], 0);
        break;
    case TARGET_SYS_lseek:
        /*
         * lseek(fd, offset, whence)
         *
         * The offset is signed and has the size of a target register,
         * so sign-extend it.
         */
        semihost_sys_lseek(cs, arc_semi_cb, regs[0], (target_long)regs[1],
                           regs[2]);
        break;
    case TARGET_SYS_fstat:
        /* fstat(fd, addr) */
        env->semihost_stat_addr = regs[1];
        semihost_sys_fstat(cs, arc_semi_stat_cb, regs[0], regs[1]);
        break;
    case TARGET_SYS_stat:
        /* stat(fname, addr) */
        env->semihost_stat_addr = regs[1];
        semihost_sys_stat(cs, arc_semi_stat_cb, regs[0], 0, regs[1]);
        break;
    case TARGET_SYS_errno:
        /* errno of the last failed call, does not change it */
        regs[0] = arc_errno_from_host(env->semihost_errno);
        break;
    default:
        qemu_log_mask(LOG_GUEST_ERROR,
                      "arc: semihosting: unimplemented semihosting syscall r8=" TARGET_FMT_lu "\n", regs[8]);
        regs[0] = (target_ulong)-1;
        break;
    }

    qemu_log_mask(CPU_LOG_INT, "arc: semihosting: semihosting syscall %s at pc=0x" TARGET_FMT_lx "\n", semihosting_syscall_to_name(regs[8]), env->pc);
}
