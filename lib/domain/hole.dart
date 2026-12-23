/// The four places a piece can be worn, listed from the top of the ear down.
enum Hole {
  helix('Helix'),
  upper('Upper lobe'),
  second('Second lobe'),
  first('First lobe');

  const Hole(this.label);
  final String label;
}
