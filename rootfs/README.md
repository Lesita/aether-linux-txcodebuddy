# Root filesystem

Staged target root filesystem. This is a plain directory tree that mirrors the
final image layout; inspect it here before it is packed by the `image` stage.

Nothing in this tree is installed onto a host system. It is regenerated from
package recipes, so treat it as a build artifact rather than a source of truth.
