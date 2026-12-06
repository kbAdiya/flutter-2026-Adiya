enum ReadingStatus {
  wantToRead('Want to Read'),
  reading('Reading'),
  finished('Finished');

  const ReadingStatus(this.label);

  final String label;
}
