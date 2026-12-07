enum Title {
  gm(longName: 'Grandmaster', shortName: 'GM'),
  im(longName: 'International Master', shortName: 'IM'),
  fm(longName: 'FIDE-Master', shortName: 'FM'),
  cm(longName: 'Candidate Master', shortName: 'CM'),
  wgm(longName: 'Woman Grandmaster', shortName: 'WGM'),
  wim(longName: 'Woman International Master', shortName: 'WIM'),
  wfm(longName: 'Woman FIDE-Master', shortName: 'WFM'),
  wcm(longName: 'Woman Candidate Master', shortName: 'WCM');

  const Title({required this.longName, required this.shortName});

  final String longName;
  final String shortName;

  static Title? getByName(String name) {
    for (final title in Title.values) {
      if (name.startsWith('${title.shortName} ')) {
        return title;
      }
    }
    return null;
  }
}
