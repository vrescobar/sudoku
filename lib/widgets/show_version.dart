import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class ShowVersion extends StatelessWidget {
  final Widget child;
  const ShowVersion({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        child,
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, asyncInfo) {
                if (asyncInfo.hasData) {
                  PackageInfo pi = asyncInfo.data!;
                  return Text(
                    "Version: ${pi.version}+${pi.buildNumber}",
                    style: Theme.of(context).textTheme.bodySmall,
                  );
                } else {
                  return Container();
                }
              }),
        ),
      ],
    );
  }
}
