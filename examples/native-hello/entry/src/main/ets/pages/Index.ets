import testNapi from 'libentry.so';

@Entry
@Component
struct Index {
  @State message: string = 'Native sum: ' + testNapi.add(20, 22).toString();

  build() {
    Column() {
      Text(this.message)
        .fontSize(24)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
