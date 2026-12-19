

(function (module) {


    module.controller('AcaDemicInformationCtrl', ['$scope', 'API', function ($scope, API) {
        var userTimezone = new Date().getTimezoneOffset() * (-1);
        $scope.CoachAcaDemicInfo = {
            AcademicInfoId: '0',
            InstitutionName: '',
            Major: '',
            InstitutionType: '',
            CompletedYear: null,
            Counselor: '',
            CounselorPhoneNumber: '',
            CounselorEmail: null,
            GPA: '',
            SATScore: '',
            ACTScore: '',
            Starr: '',
            ClassRank: '',
            Acheivement: '',
            ExtraActivity: '',
            Volunteer: '',
            VisibilityMode: '',
            PhoneNumber: '',
            Address1: '',
            Address2: '',
            City: '',
            CountryId: '',
            StateId: '',
            ZipCode: '',
        };

        $scope.sucess = '';
        var GetCountryList = function () {

            API.get("/Values/GetCountry").then(function (data) {
                $scope.GetCountryList = data;
                $scope.CoachAcaDemicInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
                $scope.CountrySelectedIndexChange();
            });

        }


        var getvisibilityMode = function (isInit) {
            API.get("/Values/GetVisibilityModes").then(function (data) {
                $scope.GetVisibilityModeList = data;
                if (isInit) { $scope.CoachAcaDemicInfo.VisibilityMode = ($scope.GetVisibilityModeList.length > 0) ? $scope.GetVisibilityModeList[0].Id : ''; }
            });
        };

        GetCountryList();

        //sGet State By Country ID
        $scope.CountrySelectedIndexChange = function () {
            API.get("/Values/GetState/" + $scope.CoachAcaDemicInfo.CountryId).then(function (data) {
                $scope.StateListByCountryID = data;
                $scope.CoachAcaDemicInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
            });
        }

        var _CleanForm = function () {

            $scope.modelErrors = [];
            $scope.TitleName = "Add New Academic Information ";
            $scope.CoachAcaDemicInfo.AcademicInfoId = '0';
            $scope.CoachAcaDemicInfo.InstitutionName = '';
            $scope.CoachAcaDemicInfo.InstitutionType = '';
            $scope.CoachAcaDemicInfo.Major = '';
            $scope.CoachAcaDemicInfo.Counselor = '';
            $scope.CoachAcaDemicInfo.CompletedYear = null,
            $scope.CoachAcaDemicInfo.CounselorPhoneNumber = '';
            $scope.CoachAcaDemicInfo.CounselorEmail = null,
            $scope.CoachAcaDemicInfo.GPA = '';
            $scope.CoachAcaDemicInfo.SATScore = '';
            $scope.CoachAcaDemicInfo.ACTScore = '';
            $scope.CoachAcaDemicInfo.Starr = '';
            $scope.CoachAcaDemicInfo.ClassRank = '';
            $scope.CoachAcaDemicInfo.Acheivement = '';
            $scope.CoachAcaDemicInfo.ExtraActivity = '';
            $scope.CoachAcaDemicInfo.Volunteer = '';
            $scope.CoachAcaDemicInfo.PhoneNumber = '';
            $scope.CoachAcaDemicInfo.Address1 = '';
            $scope.CoachAcaDemicInfo.Address2 = '';
            $scope.CoachAcaDemicInfo.City = '';
            $scope.ZipCode = '';
            $scope.CoachAcaDemicInfo.CountryId = '',
            $scope.CoachAcaDemicInfo.StateId = '',
            $scope.CoachAcaDemicInfo.VisibilityMode = '1';
            $scope.CoachAcaDemicInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
            $scope.CoachAcaDemicInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';

        };

        var GetCoachAcaDemicInfoList = function () {
            API.get("/CoachProfile/GetAcaDemicInfo").then(function (data) {
                if (data && data['Data'])
                {
                    $scope.CoachAcaDemicInfoList = data['Data'];
                }               

            });
        }

        GetCoachAcaDemicInfoList();

        $scope.close = function () {
            _CleanForm();
            //GetCoachAcaDemicInfoList();
        }

        $scope.AddCoachAcaDemicInfo = function () {
            _CleanForm();
            getvisibilityMode(true);
            $scope.TitleName = "Add Academic Information";
            // $("#add-academics").modal('show');

            global.slideModalShow('#CoachAcaDemicInfoSlider', '.page-header', 'M');

        }

        $scope.CoachAcaDemicInfoSliderCloseBtn = function () {
            global.slideModalShow('#CoachAcaDemicInfoSlider', '.page-header', 'M');
            $('#CoachAcaDemicInfoSlider.popupSlide').attr('size', '');
        }

        $scope.CoachAcaDemicInfoSliderCompExp = function () {
            global.slideModalMinMax('#CoachAcaDemicInfoSlider', '.page-header', 'M');

        }



        $scope.SummitAademicInformation = function () {
            var isModelValid = true;

            //removing dash
            if ($scope.CoachAcaDemicInfo.CounselorPhoneNumber) {
                $scope.CoachAcaDemicInfo.CounselorPhoneNumber = global.removeSpecialCharsFromNumber($scope.CoachAcaDemicInfo.CounselorPhoneNumber);
            }

            if ($scope.CoachAcaDemicInfo.PhoneNumber) {
                $scope.CoachAcaDemicInfo.PhoneNumber = global.removeSpecialCharsFromNumber($scope.CoachAcaDemicInfo.PhoneNumber);
            }

            if (isModelValid) {
                API.post("/CoachProfile/SaveAcaDemicInfo", JSON.stringify($scope.CoachAcaDemicInfo)).then(function (data) {
                    GetCoachAcaDemicInfoList();
                    global.slideModalShow('#CoachAcaDemicInfoSlider', '.page-header', 'M');
                    $('#CoachAcaDemicInfoSlider.popupSlide').attr('size', '');
                });
            }
        };

        $scope.updateAcademicInfro = function (ObjCoachAcaDemicInfo) {
            $scope.CoachAcaDemicInfo = {};
            $scope.modelErrors = [];
            getvisibilityMode(false);
            $scope.TitleName = "Edit Academic Information ";
            angular.copy(ObjCoachAcaDemicInfo, $scope.CoachAcaDemicInfo);
            global.slideModalShow('#CoachAcaDemicInfoSlider', '.page-header', 'M');

        };

        $scope.deleteCoachAcaDemicInfo = function (AcademicInfoId) {

            if (confirm('Do you want to delete?')) {
                API.delete('/CoachProfile/DelAcaDemicInfo/' + AcademicInfoId).then(function (data) {
                    GetCoachAcaDemicInfoList();

                });
            }
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));
