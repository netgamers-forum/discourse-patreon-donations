export default function divide(value, divisor) {
  const num = parseFloat(value) || 0;
  const div = parseFloat(divisor) || 1;
  return num / div;
}
