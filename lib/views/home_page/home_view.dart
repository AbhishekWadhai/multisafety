import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:multisafety/app_constants/app_strings.dart';
import 'package:multisafety/app_constants/asset_path.dart';
import 'package:multisafety/app_constants/colors.dart';
import 'package:multisafety/app_constants/textstyles.dart';
import 'package:multisafety/controllers/home_controller.dart';
import 'package:multisafety/helpers/sixed_boxes.dart';
import 'package:multisafety/routes/routes_string.dart';
import 'package:multisafety/views/home_page/home_page.dart';
import 'package:multisafety/widgets/auto_move_slider.dart';
import 'package:multisafety/widgets/my_drawer.dart';

class HomeView extends StatelessWidget {
  HomeView({super.key, required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final ScrollController _quickActionController = ScrollController();
    return Scaffold(
      endDrawer: MyDrawer(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.appMainDark,
              AppColors.appMainDark,
              // AppColors.appMainMid,
              // AppColors.appMainLight,
              // Colors.white,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
          ),
        ),
        child: Builder(
          builder: (context) {
            return CustomScrollView(
              physics: NeverScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  actions: [
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Builder(
                        builder: (drawerContext) => GestureDetector(
                          onTap: () {
                            print("Calling Drawer");
                            Scaffold.of(drawerContext).openEndDrawer();
                          },
                          child: SizedBox(
                            width: 50,
                            height: 50,
                            child: Padding(
                              padding: const EdgeInsets.all(1.0),
                              child: Image.asset(
                                Assets.mainLogo,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  automaticallyImplyLeading: false,
                  scrolledUnderElevation: 0,
                  expandedHeight: 300,
                  toolbarHeight: 120,
                  pinned: true,
                  flexibleSpace: AppBarContent(
                    controller: controller,
                    context: context,
                  ),
                ),
                SliverToBoxAdapter(
                  child: Container(
                    // transform: Matrix4.translationValues(
                    //     0.0, -50.0, 0.0), // Optional overlap
                    decoration: BoxDecoration(
                      color: AppColors.backgroundColor,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(30)),
                          ),
                          child: GestureDetector(
                            onTap: () =>
                                Get.toNamed(Routes.userDetailsDataPage),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  sb10,
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Today's Highlights",
                                          style: GoogleFonts.roboto(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          "More...",
                                          style: GoogleFonts.roboto(
                                            color: AppColors.appMainDark,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  sb10,
                                  Obx(
                                    () => AutoCarousel(
                                      selectedRange:
                                          controller.selectedRange.value,
                                    ),
                                  ),
                                  sb10,
                                ],
                              ),
                            ),
                          ),
                        ),

                        sb10,
                        const Divider(color: Colors.black87),
                        sb10,
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.all(Radius.circular(30)),
                          ),
                          child: Column(
                            children: [
                              sb20,
                              Text(
                                "Quick Actions",
                                style: GoogleFonts.roboto(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              sb12,
                              SizedBox(
                                height: 115,
                                width: MediaQuery.of(context).size.width,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ), // 👈 track padding
                                  child: Scrollbar(
                                    controller: _quickActionController,
                                    thumbVisibility: true,
                                    thickness: 2,
                                    radius: const Radius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 20.0,
                                      ),
                                      child: SingleChildScrollView(
                                        controller: _quickActionController,
                                        scrollDirection: Axis.horizontal,
                                        child: QuickActionRow(),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              sb20,
                            ],
                          ),
                        ),

                        sb10,
                        const Divider(color: Colors.black87),
                        sb6,

                        // Container(
                        //   height: 250,
                        //   decoration: BoxDecoration(
                        //     color: Color(0xFFDA6C6C),
                        //     borderRadius: BorderRadius.all(Radius.circular(20)),
                        //   ),
                        //   child: DashboardPage(
                        //     homeController: controller,
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  fillOverscroll: true,
                  child: Container(color: AppColors.backgroundColor),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Row QuickActionRow() {
    return Row(
      children: [
        MyGridQuick(
          image: Image.asset(Assets.workPermit),
          activity: "Create Permit",
          onTap: () => handleFormAccess(
            requiredPermissions: ["Workpermit Creation"],
            formType: "workpermit",
            successMessage: "Work Permit Created Successfully",
            errorMessage: "Not Authorized to create Workpermit",
          ),
        ),
        MyGridQuick(
          image: Image.asset(Assets.tbtMeeting),
          activity: "TBT Meeting",
          onTap: () => handleFormAccess(
            requiredPermissions: ["Safety Creation", "Meeting Creation"],
            formType: "meeting",
            successMessage: "TBT Meeting Created Successfully",
            errorMessage: "Not Authorized to create TBT Meeting",
          ),
        ),
        MyGridQuick(
          image: Image.asset(Assets.safetyInduction),
          activity: "Safety Induction",
          onTap: () => handleFormAccess(
            requiredPermissions: ["Safety Creation", "Induction Creation"],
            formType: "induction",
            successMessage: "Safety Induction Created Successfully",
            errorMessage: "Not Authorized to create Induction",
          ),
        ),
        MyGridQuick(
          image: Image.asset(Assets.specificTraining),
          activity: "Specific Training",
          onTap: () => handleFormAccess(
            requiredPermissions: [
              "Safety Creation",
              "Specific Training Creation",
            ],
            formType: "specific",
            successMessage: "Specific Traiing Created Successfully",
            errorMessage: "Not Authorized to create Specific Traiing",
          ),
        ),
        MyGridQuick(
          image: Image.asset(Assets.uauc),
          activity: "Observation",
          onTap: () => handleFormAccess(
            requiredPermissions: ["UAUC Creation", "Observation Reporting"],
            formType: "uauc",
            successMessage: "Observation Reported Successfully",
            errorMessage: "Not Authorized to Report Observation",
          ),
        ),
        MyGridQuick(
          image: Image.asset(Assets.safetyReport),
          activity: "Safety Reporting",
          onTap: () => handleFormAccess(
            requiredPermissions: [
              "Safety Creation",
              "UAUC Prevention Action",
              "Safety Reporting",
            ],
            formType: "safetyreport",
            successMessage: "Safety Data Reported Successfully",
            errorMessage: "Not Authorized to create Safety Report ",
          ),
        ),
        MyGridQuick(
          image: Image.asset(Assets.checklist),
          activity: "Create Checklist",
          onTap: () => handleFormAccess(
            requiredPermissions: ["UAUC Creation", "Checklist Creation"],
            formType: "checklist",
            successMessage: "Checklist Created Successfully",
            errorMessage: "Not Authorized to create Checklist ",
          ),
        ),
        MyGridQuick(
          image: Image.asset(Assets.incident),
          activity: "Report Incident",
          onTap: () => handleFormAccess(
            requiredPermissions: ["UAUC Creation", "Incident Reporting"],
            formType: "incident",
            successMessage: "Incident Reported Successfully",
            errorMessage: "Not Authorized to report Incident ",
          ),
        ),
        // MyGridQuick(
        //     image: Image.asset(Assets.violation),
        //     activity: "Violation Notice",
        //     onTap: () async {
        //       var result = await Get.toNamed(
        //         Routes.formPage,
        //         arguments: ['violation', <String, dynamic>{}, false],
        //       );
        //       if (result == true) {
        //         Get.snackbar("Violation Notice Created", "");
        //       }
        //     }),
      ],
    );
  }
}

class AppBarContent extends StatelessWidget {
  AppBarContent({super.key, required this.controller, required this.context});

  final HomeController controller;
  BuildContext context;

  @override
  Widget build(context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SafeArea(
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.9, -0.9),
                    radius: 1.6,
                    colors: [
                      Colors.white.withAlpha(200),
                      AppColors.appMainMid, // subtle white highlight
                      AppColors.appMainDark,

                      AppColors.appMainDark,
                    ],
                    stops: const [0.0, 0.25, 0.6, 1.0],
                  ),
                  // gradient: LinearGradient(
                  //   colors: [
                  //     AppColors.appMainDark, // deep green (bottom)
                  //     AppColors.appMainMid, // mid green
                  //     Colors.white,
                  //     // subtle highlight (NOT full white)
                  //   ],
                  //   stops: const [0.0, 0.6, 1.0],
                  //   begin: Alignment.bottomCenter,
                  //   end: Alignment.topRight,
                  // ),
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(0), // Set bottom-left radius
                    bottomRight: Radius.circular(0), // Set bottom-right radius
                  ),
                ),
                child: DefaultTextStyle(
                  style: TextStyle(color: Color(0xFF1F1F23)),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            // Prevents overflow by taking only available space
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10.0,
                                horizontal: 20.0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 10),
                                  GestureDetector(
                                    onTap: () {
                                      _showProjectSelector();
                                    },
                                    child: Row(
                                      children: [
                                        const SizedBox(width: 3),
                                        Flexible(
                                          child: Text(
                                            Strings.endpointToList['project']?['projectName'] ??
                                                "",
                                            style: TextStyles.appBarTextStyle,
                                            overflow: TextOverflow
                                                .ellipsis, // Prevents overflow
                                          ),
                                        ),
                                        sb1,
                                        Flexible(
                                          child: Text(
                                            ", ${Strings.endpointToList['project']?['siteLocation'] ?? ""}",
                                            style: TextStyles.appBarTextStyle,
                                            overflow: TextOverflow
                                                .ellipsis, // Prevents overflow
                                          ),
                                        ),
                                        sb2,
                                        Icon(
                                          Icons.keyboard_arrow_down_rounded,
                                          color: Colors.white,
                                          size: 30,
                                        ),
                                        SizedBox(width: 40),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        " ${Strings.userName},",
                                        style: TextStyles.appBarSubTextStyle,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      const SizedBox(width: 3),
                                      Text(
                                        DateFormat(
                                          'd, MMM',
                                        ).format(DateTime.now()),
                                        style: TextStyles.appBarSubTextStyle,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      sb8,
                      Container(
                        decoration: const BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.all(Radius.circular(20)),
                        ),
                        padding: const EdgeInsets.only(
                          top: 0.0,
                          left: 8,
                          right: 8,
                          bottom: 1,
                        ), // Adds spacing inside the container
                        child: Column(
                          children: [
                            GridView(
                              shrinkWrap:
                                  true, // Allows GridView to size dynamically
                              // physics:
                              //     const NeverScrollableScrollPhysics(), // Prevents scrolling inside the grid
                              padding: EdgeInsets
                                  .zero, // Removes any default padding
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 5, // Two items per row
                                    mainAxisSpacing:
                                        0, // No extra vertical spacing
                                    crossAxisSpacing:
                                        0.0, // Spacing between items horizontally
                                    childAspectRatio:
                                        0.8, // Adjusts the child width/height ratio
                                  ),
                              children: [
                                if (Strings.roleName == "Execution" ||
                                    Strings.roleName == "Management" ||
                                    Strings.roleName == "Project Manager" ||
                                    Strings.roleName == "Admin"
                                // &&
                                //     Strings.endpointToList['project']
                                //             ?["workpermitAllow"] ==
                                //         "yes"
                                )
                                  MyGrid(
                                    avatarColor: Colors.red[100]!,
                                    image: Image.asset(Assets.workPermit),
                                    activity: "Work Permit",
                                    onTap: () {
                                      Get.toNamed(
                                        Routes.modulePage,
                                        arguments: ["workpermit"],
                                      );
                                    },
                                  ),
                                MyGrid(
                                  avatarColor: Colors.red[100]!,
                                  image: Image.asset(Assets.tbtMeeting),
                                  activity: "TBT Meeting",
                                  onTap: () {
                                    Get.toNamed(
                                      Routes.modulePage,
                                      arguments: ["meeting"],
                                    );
                                  },
                                ),
                                MyGrid(
                                  avatarColor: Colors.red[100]!,
                                  image: Image.asset(Assets.safetyInduction),
                                  activity: "Induction",
                                  onTap: () {
                                    Get.toNamed(
                                      Routes.modulePage,
                                      arguments: ["induction"],
                                    );
                                  },
                                ),
                                MyGrid(
                                  avatarColor: Colors.red[100]!,
                                  image: Image.asset(Assets.specificTraining),
                                  activity: "Specific Training",
                                  onTap: () {
                                    Get.toNamed(
                                      Routes.modulePage,
                                      arguments: ["specific"],
                                    );
                                  },
                                ),
                                if (Strings.roleName == "Execution" ||
                                    Strings.roleName == "Management" ||
                                    Strings.roleName == "Project Manager" ||
                                    Strings.roleName == "Admin" &&
                                        Strings.endpointToList['project']?["workpermitAllow"] ==
                                            "yes")
                                  MyGrid(
                                    avatarColor: Colors.red[100]!,
                                    image: Image.asset(Assets.calendar),
                                    activity: "Weekly Permit",
                                    onTap: () {
                                      Get.toNamed(
                                        Routes.modulePage,
                                        arguments: ["workpermitdaily"],
                                      );
                                    },
                                  ),
                                MyGrid(
                                  avatarColor: Colors.red[100]!,
                                  image: Image.asset(Assets.uauc),
                                  activity: "Observations",
                                  onTap: () {
                                    Get.toNamed(
                                      Routes.modulePage,
                                      arguments: ["uauc"],
                                    );
                                  },
                                ),
                                MyGrid(
                                  avatarColor: Colors.red[100]!,
                                  image: Image.asset(Assets.incident),
                                  activity: "Incident Report",
                                  onTap: () {
                                    Get.toNamed(
                                      Routes.modulePage,
                                      arguments: ["incident"],
                                    );
                                  },
                                ),
                                MyGrid(
                                  avatarColor: Colors.red[100]!,
                                  image: Image.asset(Assets.safetyReport),
                                  activity: "Safety Report",
                                  onTap: () {
                                    Get.toNamed(
                                      Routes.modulePage,
                                      arguments: ["safetyreport"],
                                    );
                                  },
                                ),
                                MyGrid(
                                  avatarColor: Colors.red[100]!,
                                  image: Image.asset(Assets.formats),
                                  activity: "Formats",
                                  onTap: () {
                                    Get.toNamed(
                                      Routes.modulePage,
                                      arguments: ["format"],
                                    );
                                  },
                                ),
                                MyGrid(
                                  avatarColor: Colors.red[100]!,
                                  image: Image.asset(Assets.checklist),
                                  activity: "checklists",
                                  onTap: () {
                                    Get.toNamed(
                                      Routes.modulePage,
                                      arguments: ["checklist"],
                                    );
                                  },
                                ),
                                // MyGrid(
                                //   avatarColor: Colors.red[100]!,
                                //   image: Image.asset(Assets.checklist),
                                //   activity: "Labour Pool",
                                //   onTap: () {
                                //     Get.toNamed(Routes.modulePage,
                                //         arguments: ["labour"]);
                                //   },
                                // ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showProjectSelector() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: Strings.endpointToList["mappedProjects"].length,
          itemBuilder: (_, index) {
            final project = Strings.endpointToList["mappedProjects"][index];
            return ListTile(
              leading: const Icon(Icons.location_on_rounded, color: Colors.red),
              title: Text(project['projectName'] ?? ''),
              subtitle: Text(project['siteLocation'] ?? ''),
              onTap: () {
                controller.changeProject(project);
              },
            );
          },
        ),
      ),
    );
  }
}

Future<void> handleFormAccess({
  required List<String> requiredPermissions,
  required String formType,
  required String successMessage,
  required String errorMessage,
}) async {
  final hasPermission = Strings.permisssions.any(requiredPermissions.contains);

  if (!hasPermission) {
    ScaffoldMessenger.of(Get.context!).showSnackBar(
      SnackBar(backgroundColor: Colors.red, content: Text(errorMessage)),
    );
    return;
  }

  final result = await Get.toNamed(
    Routes.formPage,
    arguments: [formType, <String, dynamic>{}, false],
  );

  if (result == true) {
    Get.snackbar(
      successMessage,
      "",
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }
}


// onTap: () async {
          //   if (Strings.permisssions.contains("Workpermit Creation")) {
          //     var result = await Get.toNamed(
          //       Routes.formPage,
          //       arguments: ['workpermit', <String, dynamic>{}, false],
          //     );
          //     if (result == true) {
          //       Get.snackbar("Work Permit Created Successfully", "",
          //           backgroundColor: Colors.green, colorText: Colors.white);
          //     }
          //   } else {
          //     ScaffoldMessenger.of(Get.context!).showSnackBar(
          //       SnackBar(
          //           backgroundColor: Colors.red,
          //           content: Text("Not Authorized to create Workpermit")),
          //     );
          //   }
          // }