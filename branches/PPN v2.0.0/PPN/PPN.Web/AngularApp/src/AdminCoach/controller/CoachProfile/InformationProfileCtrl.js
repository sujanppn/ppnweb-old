(function (module) {

    module.controller('InformationProfileCtrl', ['$scope', 'API', 'FileReaderJS', '$upload', 'blockUI', '$timeout', '$window',
    function ($scope, API, FileReaderJS, $upload, blockUI, $timeout, $window) {
       $window.document.title = "Profile";
       var userTimezone = new Date().getTimezoneOffset() * (-1);
       $scope.CoachInfo = {
           FirstName: '',
           LastName: '',
           Email: '',
           UserProfileImage: '',
           Gender: 'M',
           Ethnicity: '',
           DateOfBirth: '',
           SportsId: '1',
           AvailableId: '',
           Availability: '',
           UnAvailabilityNote: '',
           AvailableState: '',
           //DailyCalorieTarget: '',
           PhoneNumber: '',
           CellNumber: null,
           HeightFeet: 0,
           HeightInch: 0,
           Weight: 0,
           WeightUnit: '10',
           SportsName: '',
           EthnicityName: ''
       };
       $scope.StateNotes = {}

       $scope._statusText = '';
       $scope.BMI = '0.0';
       $scope.mode = '';

       var d = new Date();
       var retriveDateFormate = (d.getMonth() + 1) + "/" + d.getDate() + "/" + d.getFullYear();
       var Today = moment(retriveDateFormate).format("MM/DD/YYYY")

       $scope._availableModel = {
           AvailableDate: Today
       };

       var _orgId = 0;
       if (localStorage._OrgId && localStorage._OrgId !== '0') {
           _orgId = localStorage._OrgId;
       }
       var _orgSeasonId = 0;
       if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
           _orgSeasonId = localStorage._OrgSeasonId;
       }

       var myUserId = localStorage._userId;

       //$scope.kendoWeightFormat = '#.0'// "'#'";
       var savedGender = '';
       var caclBMI = function () {
           //http://www.calcbmi.com/

           if ($scope.CoachInfo.HeightFeet != 0 && $scope.CoachInfo.Weight != 0) {

               if ($scope.CoachInfo.HeightInch == '') {
                   $scope.CoachInfo.HeightInch = 0;
               }
               $scope.feetToInch = $scope.CoachInfo.HeightFeet * 12;
               $scope.totalInch = parseInt($scope.feetToInch, 10) + parseInt($scope.CoachInfo.HeightInch, 10);

               $scope.squreInch = parseInt($scope.totalInch) * parseInt($scope.totalInch);

               //Kg
               if ($scope.CoachInfo.WeightUnit == 7) {
                   $scope.BMI = ((parseFloat(($scope.CoachInfo.Weight) * 2.20462) * 703) / parseInt($scope.squreInch));
                   //$scope.kendoWeightFormat = '#.0';

               }
                   //Lbs
               else if ($scope.CoachInfo.WeightUnit == 10) {
                   $scope.BMI = ((parseFloat($scope.CoachInfo.Weight) * 703) / parseInt($scope.squreInch));
                   //$scope.kendoWeightFormat = '#';
                   //$scope.CoachInfo.Weight = $scope.CoachInfo.Weight * 2.20;
               }

           }
           else {
               $scope.BMI = '0.0';
               // $scope.kendoWeightFormat = "'#.0'";
           };

       };
       $scope.calculateBmi = function () {
           caclBMI();
       };
       var LastUnit;
       $scope.calculateBmi11 = function () {
           if ($scope.CoachInfo.WeightUnit == 7 && LastUnit != 7) {
               $scope.CoachInfo.Weight = $scope.CoachInfo.Weight / 2.20462;
               LastUnit = 7;
               //$scope.kendoWeightFormat = '#.0';
           }
           //Lbs
           if ($scope.CoachInfo.WeightUnit == 10 && LastUnit != 10) {
               $scope.CoachInfo.Weight = $scope.CoachInfo.Weight * 2.20462;
               LastUnit = 10;
               //$scope.kendoWeightFormat = '#';

           };
           caclBMI();
       };
       API.get("/Measurement/GetUnitsByType/Weight").then(function (data) {
           $scope.GetMeasurementList = data;
           $scope.CoachInfo.WeightUnit = ($scope.GetMeasurementList.length > 0) ? $scope.GetMeasurementList[0].Id : '';
       });
       var getSportsList = function () {
           $scope.GetSportList = [];
           API.get("/SportsType").then(function (data) {
               $scope.GetSportList = data;
               //$scope.CoachInfo.SportsId = ($scope.GetSportList.length > 0) ? $scope.GetSportList[0].Id : '';
           });
       };
       getSportsList();
       var getProfileInfo = function () {
           //  API.get("/CoachProfile/GetBasicInitialInfo", { ShowLoader: true }).then(function (data) {
           API.get("/CoachProfile/GetCoachPublicProfile/" + _orgId + '/' + _orgSeasonId, { ShowLoader: true }).then(function (data) {
               if (data != null && data != undefined) {

                   data = data.data;
                   $scope.CoachInfo = data;
                   $scope.CoachInfo.Email = data.UserEmail;
                   $scope.CoachInfo.DateOfBirth = data.BirthDate;
                   $scope.CoachInfo.Ethnicity = data.EthnicityId;

                   savedGender = $scope.CoachInfo.Gender;

                   caclBMI();
                   if (data.UserAbsence != null) {
                       $scope._newNote = {};
                       angular.copy(data.UserAbsence, $scope._newNote);
                   }
                   if (data.WeightUnit == null) {
                       $scope.CoachInfo.WeightUnit = 10;
                   }
                   var tempDOB = $scope.CoachInfo.DateOfBirth;
                   $scope.CoachInfo.DateOfBirth = moment.utc(tempDOB).format('MM/DD/YYYY');
                   if ($scope.CoachInfo.UserProfileImage != null && $scope.CoachInfo.UserProfileImage != '') {
                       $scope.UserProfileImage = $scope.CoachInfo.UserProfileImage + global.getMillisecondQueryString();
                       localStorage._ProfileImage = $scope.UserProfileImage;
                       $("#navUserPhoto").attr('src', localStorage._ProfileImage);
                   }
                   else {
                       $scope.CoachInfo.UserProfileImage = baseURL + '/Content/images/dummy-profile-img.png';
                   }
                   if ($scope.GetSportList && $scope.GetSportList.length > 0) {
                       $scope.CoachInfo.SportsName = global.getMatchedPropertyByProperty($scope.GetSportList, "Id", $scope.CoachInfo.SportsId, "Value");
                   }
                   GetEthnicityList(false);
                   StatusSwitch();
               }
               else {
                   GetEthnicityList(true);
               }
           });
       }
       getProfileInfo();
       $scope.callGetUserInfo = function () {
           getProfileInfo();
       };

       $scope.returnDate = '';
       var GetEthnicityList = function (isTrue) {
           API.get("/Values/GetEthnicity").then(function (data) {

               $scope.EthnicityList = data;
               if (isTrue) {
                   $scope.CoachInfo.Ethnicity = ($scope.EthnicityList.length > 0) ? $scope.EthnicityList[0].Id : '';
               }

               if ($scope.EthnicityList) {
                   $scope.CoachInfo.EthnicityName = global.getMatchedPropertyByProperty($scope.EthnicityList, "Id", $scope.CoachInfo.Ethnicity, "Value");
               }

           });
       };

       function StatusSwitch() {
           if ($scope.CoachInfo.UserUnavailable == null || $scope.CoachInfo.UserUnavailable.AvailState == '' || $scope.CoachInfo.UserUnavailable.AvailState == "Available") {
               $scope.ReturnEndDate = '';
               $scope.CoachInfo.AvailableState = '';
               $scope.mode = "Available";
               if ($scope.CoachInfo.UserUnavailable != null && $scope.CoachInfo.UserUnavailable.AvailState != '') {
                   $scope.mode = $scope.CoachInfo.UserUnavailable.AvailState;
               }
               $("#note-div").hide();
               $("#statusname").html();
           }
           else {
               $scope.CoachInfo.AvailableState = '';
               if ($scope.CoachInfo.UserUnavailable.AvailStateLookupName == 'injured') {
                   $scope.CoachInfo.AvailableState = "(" + $scope.CoachInfo.UserUnavailable.InjuryStatusName + " ," + $scope.CoachInfo.UserUnavailable.InjuryTypeName + ")";
               }
               var rDate = $scope.CoachInfo.UserUnavailable.ToDate;
               $scope.CoachInfo.UnAvailabilityNote = $scope.CoachInfo.UserUnavailable.Remarks;
               var omitTime = moment.utc(rDate).format('MM/DD/YYYY');
               $scope.ReturnEndDate = "Expected Return Date : " + omitTime;
               $scope.mode = $scope.CoachInfo.UserUnavailable.AvailState;
               $("#note-div").show();
           }
       }
       $scope.modelErrors = [];
       $scope.UserProfileImage = baseURL + '/Content/images/dummy-profile-img.png';
       $scope.cropped = { ImgCoach: '' };
       $scope.selectedImgCoach = '';
       $scope.UploadImage = function () {
           if ($scope.cropped.ImgCoach != '') {
               $scope.UserProfileImage2 = $scope.cropped.ImgCoach;
               global.slideModalShow('#uploadProfileImageSlider', '.page-header');
               $('#uploadProfileImageSlider.popupSlide').attr('size', '');
           }
       }
       $('input[type=file]#fileInputCoach').on('change', function (evt) {
           var file = evt.currentTarget.files[0];
           if (window.FileReader) {
               var reader = new FileReader();
               reader.onload = function (evt) {
                   $scope.$apply(function ($scope) {
                       $scope.selectedImgCoach = evt.target.result;
                   });
               };
               reader.readAsDataURL(file);
           }
           else {
               //For safari and lower browsers
               FileReaderJS.convertToBase64String($upload, file, $scope, 'selectedImgCoach');
           }
       });
       $scope.addVal = [{ "Id": 22148, "Value": "Add More" }];

       $scope.modalPopUp = function () {
           if ($scope.CoachInfo.SportsId == 22148)
               $("#add-address").modal('show');
       };

       $scope.AvailableChange = function () {
           $scope.$broadcast('sliderOpenChangeAvailableStatus', $scope.CoachInfo.UserUnavailable);
       };

       $scope.CancleClick = function () {
           $scope.CoachInfo.AvailableState = "";
       }

       var closeForm = function () {
           $scope.modelErrors = [];
           $scope.CoachInfo.UnAvailabilityNote = '';
           $scope.CoachInfo.AvailableId = '';
           //$scope.CoachInfo.AvailableId = ($scope.GetAvailableList.length > 0) ? $scope.GetAvailableList[0].Id : '';
       }
       $scope.closeAvailable = function () {
           closeForm();
       }
       $scope.SummitCoachInfo = function () {
           $scope.modelErrors = [];
           var isModelValid = true;
           if ($scope.CoachInfo.Weight > 5000) {
               $scope.CoachInfo.Weight = 5000;
           }
           if ($scope.CoachInfo.HeightFeet > 7 || $scope.CoachInfo.HeightInch > 11) {
               $scope.CoachInfo.HeightFeet = 7;
               $scope.CoachInfo.HeightInch = 0;
           }
           if ($scope.UserProfileImage2.length > 500) {
               $scope.CoachInfo.UserProfileImage = $scope.UserProfileImage2.substring($scope.UserProfileImage2.indexOf('base64') + 7);
           }
           else {
               $scope.CoachInfo.UserProfileImage = '';
           }
           if ($scope.CoachInfo.PhoneNumber) {
               $scope.CoachInfo.PhoneNumber = global.removeSpecialCharsFromNumber($scope.CoachInfo.PhoneNumber);
           }

           if ($scope.CoachInfo.Ethnicity == 0 || $scope.CoachInfo.Ethnicity == '0') {
               $scope.CoachInfo.Ethnicity = '';
           }
           if (isModelValid) {
               API.post("/CoachProfile/SaveInitialProfile", JSON.stringify($scope.CoachInfo)).then(function (data) {
                   getProfileInfo();
                   global.slideModalShow('#CoachProfileInitialInfo', '.page-header');
                   $('#CoachProfileInitialInfo.popupSlide').attr('size', '');
               });
           }
       }
       $scope.openImageUploadSlider = function () {
           $scope.selectedImgCoach = '';
           $scope.cropped.ImgCoach = ' ';
           global.slideModalShow('#uploadProfileImageSlider', '.page-header', 'S');
		   $("#fileInputCoach").replaceWith($("#fileInputCoach").val('').clone(true));
		   angular.element(document.querySelector("#nameOfSelectedFile")).val("");
		   $('nameOfSelectedFile').val(null);
       };
       $scope.uploadProfileImageSliderCompExp = function () {
           global.slideModalMinMax('#uploadProfileImageSlider', '.page-header', 'S');
       };
       $scope.uploadProfileImageSliderCloseBtn = function () {
           global.slideModalShow('#uploadProfileImageSlider', '.page-header');
           $('#uploadProfileImageSlider.popupSlide').attr('size', '');
       };
       $scope.getMaleVal = function (val) {

           $('.female').removeClass('female1 active');
           $('.male').addClass('male1 active');
       };
       $scope.getFemaleVal = function (val) {

           $('.male').removeClass('male1 active');
           $('.female').addClass('female1 active');

       };
       $scope.OpenCoachProfileInitialInfoSlider = function () {
           $scope.UserProfileImage2 = $scope.UserProfileImage;
           if (savedGender == 'M') {
               $('.female').removeClass('female1 active');
               $('.male').addClass('male1 active');
           }
           if (savedGender == 'F') {
               $('.male').removeClass('male1 active');
               $('.female').addClass('female1 active');
           }
           global.slideModalShow('#CoachProfileInitialInfo', '.page-header');
       };
       $("#CoachProfileInitialInfoCloseBtn").click(function (e) {
           global.slideModalShow('#CoachProfileInitialInfo', '.page-header');
           $('#CoachProfileInitialInfo.popupSlide').attr('size', '');
       });
       $('#CoachProfileInitialInfoCompExp').click(function () {
           global.slideModalMinMax('#CoachProfileInitialInfo', '.page-header');
       });

       global.sliderResize();
       $('.popupSlideBody').enscroll({
           showOnHover: true,
           verticalTrackClass: 'track',
           verticalHandleClass: 'handle'
       });
       function callkendoPanelBar() {
           setTimeout(function () {
               $("#panelbar").kendoPanelBar();
           }, 2000);
       }; callkendoPanelBar();

   }]);
    
})(angular.module('AdminCoachModuleSPA'));