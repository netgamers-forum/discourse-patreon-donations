export default function subtract(value, subtrahend) {
  const num = parseFloat(value) || 0;
  const sub = parseFloat(subtrahend) || 0;
  return num - sub;
}
