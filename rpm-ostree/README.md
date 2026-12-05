# rpm-ostree packages

Export the explicitly requested layered packages and base-package removals from
the booted deployment. Base removals are prefixed with `!` in `packages.txt`:

```sh
./rpm-ostree/export.sh
```

Apply every layered package and base-package removal in `packages.txt` to the
current deployment:

```sh
./rpm-ostree/setup.sh
```

Stage an operating-system and layered-package upgrade:

```sh
./rpm-ostree/update.sh
```

Both setup and update create a new deployment. Reboot to start using it.
