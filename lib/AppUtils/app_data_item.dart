import '../AppUtils/app_export_file.dart';

List settingTitle = [
  [AssetsImage.personBottomTab, 'Profile'],
  [AssetsImage.changePasswordIconSVG, 'Change Password'],
  [AssetsImage.themeIconSvg, 'Theme'],
  [AssetsImage.referralIconSVG, 'Referral Program'],
  [AssetsImage.notificationSVG, 'Notification'],
  [AssetsImage.recentlyIconSVG, 'Recently'],
];

Map<int, String> bottomTaberHeading = {
  1: "Home",
  2: "Search",
  3: "Add",
  4: "Chat",
  5: "Profile",
};

List dummyText = ["Home", "Property Type", "Square Footage"];
List chatSettingIcon = [
  [AssetsImage.starSvg, 'Favorite'],
  [AssetsImage.chatIconSVG, 'Chat'],
  [AssetsImage.callIconSvg, 'Call'],
  // [AssetsImage.calendarIcon, 'Calendar'],
  [AssetsImage.notificationSVG, 'Notification'],
];

List chatHeading = [
  [AssetsImage.addIconSvg, 'New Chat'],
  [AssetsImage.inviteUserSvg, 'Invite User'],
  [AssetsImage.archiveSvg, 'Archive'],
];

var homeDetailList = ["Building", "Rooms", "Measurement", "Land"];

/// Home Screen

List HospitalityList = ["Building", "Measurements", "Land"];

Map<String, dynamic> PropertyItem = {
  "Property Type": "",
  "Annual Property Taxes": "",
  "Community Name": "",
  "Square Footage": "",
  "Title": "",
  "Building Type": "",
  "Land Size": "",
  "Neighbourhood Name": "",
  "Built in": "",
  "Subdivision Name": "",
  "Parking Type": "",
  // "Age Of Building": "",
  "Storeys": "",
  "Parcel Number": "",
  "Total Parking Spaces": "",
};

Map<String, dynamic> propertyBuildingItem = {
  "Bathrooms": [
    {"Bathroom": 0},
    {"Partial": 0},
  ],
  "Bedrooms": [
    {"Bedroom": 0},
    {"Partial": 0},
  ],
  "Building Feature": [
    {"Features": ""},
    {"Foundation Type": ""},
    {"Construction Material": ""},
    {"Present Use": ""},
    {"Structures": ""},
    {"Building Amenities": ""},
  ],
  "Interior Feature": [
    {"Appliances Included": ""},
  ],
  "Heating & Cooling": [
    {"Heating Type": ""},
    {"Cooling": ""},
  ],
  "Utilities": [
    {"Utility Sewer": ""},
    {"Utility Type": ""},
    {"Water": ""},
  ],
  "Exterior Features": [
    {"Roof Style": ""},
    {"Exterior Finish": ""},
    {"Pool Type": ""},
  ],
  "Neighbourhood Features": [
    {"Community Features": ""},
    {"Amenities Nearby": ""},
  ],
  "Maintenance or Condo Information": [
    {"Maintenance Fees": ""},
    {"Maintenance Fees Include": ""},
  ],
  "Parking": [
    {"Parking Type": ""},
    {"Total Parking Spaces": ""},
  ],
};

Map<String, dynamic> propertyMeasurementItem = {
  "Measurement": [
    {"Square Footage": ""},
    {"Total Finished Area": ""},
  ],
};

Map<String, dynamic> propertyLandItem = {
  "Other Property Information": [
    {"Zoning Description": ""},
    {"Lease Type": ""},
    {"Access": ""},
    {"Zoning Type": ""},
    {"View": ""},
  ],
  "Lot Feature": [
    {"Landscape Features": ""},
    {"Lease Type": ""},
    {"View": ""},
  ],
  "Waterfront Feature": [
    {"Waterfront Name": ""},
  ],
};

Map<String, dynamic> propertyRoomItem = {
  "Main level": [
    {"Primary Bedroom": ""},
    {"Living room": ""},
    {"Dining room": ""},
    {"Kitchen": ""},
    {"Bedroom": ""},
    {"4pc Ensuite bath": ""},
  ],
  "Upper level": [
    {"Bedroom": ""},
    {"Living room": ""},
  ],

  "Second Level": [
    {"Primary Bedroom": ""},
    {"Bedroom": ""},
    {"4pc Bathroom": ""},
    {"Living room": ""},
  ],
  "Third level": [
    {"Other": ""},
  ],
  "Upper Level": [
    {"Primary Bedroom": ""},
    {"Bedroom": ""},
    {"Bedroom": ""},
  ],
};
List galleryTaber = ["All", "Photos", "Videos"];
List propertyType = [
  "Single Family",
  "Other",
  "Agriculture",
  "Vacant Land",
  "Office",
  "Multi-family",
  "Business",
  "Retail",
  "Recreational",
  "Hospitality",
  "Parking",
  "Industrial",
  "Institutional - Special Purpose",
];
// Map<String, bool> propertyType = {
//   "Single Family": true,
//   "Other": false,
//   "Vacant Land": false,
//   "Agriculture": false,
//   "Office": false,
//   "Multi-family": false,
//   "Business": false,
//   "Retail": false,
//   "Recreational": false,
//   "Hospitality": false,
//   "Parking": false,
//   "Industrial": false,
//   "Institutional - Special Purpose": false,
// };

var createAppointmentTopicHeading = [
  "Mortgage",
  "Sell",
  "Buy",
  "Re-Finance",
  "Other",
];

var headingFilter = [
  "Property Type",
  "Building",
  "View from Property",
  "What's included",
  "Land",
  "Ownership type",
  "Listing details",
];

var headingCommerciaFilter = [
  "Property Type",
  "Building",
  "Land",
  "Listing details",
];

var headingListValue = [
  "Open Houses Only",
  "Live Streams Only",
  "Listings With Visible Offers Only",
];
var condoFilter = [
  "Property Type",
  "Building",
  "View from Property",
  "What's included",
  "Ownership type",
  "Listing details",
];
var ResidentialFilter = [
  "Property Type",
  "Building",
  "View from Property",
  "What's included",
  "Land",
  "Ownership Type",
  "Listing details",
];

var commercialInstitutionalFilter = [
  "Property Type",
  "Building",
  "Listing details",
];
var commercialAgricultureFilter = [
  "Property Type",
  "Farm Type"
      "Building",
  "Land",
  "Listing details",
];
var commercialOfficeFilter = [
  "Property Type",
  "Building",
  "Land",
  "Listing details",
];
var commercialRetailFilter = ["Property Type", "Building", "Listing details"];
var commercialBusinessFilter = ["Property Type", "Building", "Listing details"];
var commercialHospitalityFilter = [
  "Property Type",
  "Building",
  "Land",
  "Listing details",
];

var commercialVacantLandFilter = [
  "Property Type",
  "Building",
  "Land",
  "Listing details",
];
var commercialIndustrialFilter = [
  "Property Type",
  "Building",
  "Land",
  "Listing details",
];
var commercialMultiFamilyFilter = [
  "Property Type",
  "Rooms",
  "Building",
  "Listing details",
];
var vacantLandFilter = [
  "Property Type",
  "Building",
  "View from Property",
  "Land",
  "Listing details",
];
var recreationalFilter = [
  "Property Type",
  "Building",
  "View from Property",
  "What's included",
  "Land",
  "Listing details",
];
var multiFamilyFilter = [
  "Property Type",
  "Rooms"
      "Building",
  "View from Property",
  "What's included",
  "Listing details",
];
var parkingFilter = [
  "Property Type",
  "Building",
  "View from Property",
  "Land",
  "Listing details",
];
var agricultureFilter = [
  "Property Type",
  "Farm type",
  "Building",
  "View from Property",
  "Land",
  "Listing details",
];

var condoSoldFilter = ["Property Type", "Building", "Land", "Ownership type"];
var ResidentialSoldFilter = [
  "Property Type",
  "Building",
  "Land",
  "Ownership type",
];
var vacantLandSoldFilter = ["Property Type", "Building", "Land"];
var recreationalSoldFilter = ["Property Type", "Building", "Land"];
var multiFamilySoldFilter = [
  "Property Type",
  "Rooms",
  "Building",
  "Ownership type",
];
var parkingSoldFilter = ["Property Type", "Building", "Land"];
var agricultureSoldFilter = ["Property Type", "Building", "Land"];
List meetType = [
  [AssetsImage.videoSvg, 'Video'],
  [AssetsImage.callIconSvg, 'Voice'],
  [AssetsImage.inPersonIconSvg, 'In-Person'],
];
List loginHeading = ["Email", "Phone"];

var requestCall = ["Buy", "Sell", "Rent", "Re-Finance", "Other"];

List reasonReject = [
  [false, 'Blur Image'],
  [false, 'Invalid ID'],
  [false, 'Duplicate ID'],
];

List customReinder = [
  ["1 Hour", '1_hour', false],
  ["Tonight", 'tonight', false],
  ["Tomorrow", 'tomorrow', false],
  ["This Weekend", 'this_weekend', false],
  ["Custom Reminder", 'custom_reminder', false],
];
// List<Location> locations = [
//   Location(LatLng(13.192594280276914, 80.30864386287254), "KFC"),
//   Location(LatLng(13.190922964992797, 80.3067341301787), "McDonald's"),
//   Location(LatLng(13.18791456868715, 80.30750660632454), "Subway"),
//   Location(LatLng(13.188269728511436, 80.30568270431355), "Starbucks"),
// ];
