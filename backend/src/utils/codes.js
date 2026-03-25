export function uniqueCode(prefix) {
  const seed = Date.now().toString().slice(-6);
  return `${prefix}-${seed}`;
}
