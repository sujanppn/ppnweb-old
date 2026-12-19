
(function (module) {


    module.controller('AcademicInformationCtrl', ['$scope', 'API', 'localStorageService', function ($scope, API, localStorageService) {

        $scope.AcaDemicInfo = {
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
            UserId: 0
        };

        // if parent 
        if (localStorage._UserType) {
            $scope._userType = localStorage._UserType;
        }
        var _selectedChildUserId = 0;
        var _selectedSportsId = 0;
        var _isParent = false;
        if ($scope._userType === "Parent") {
            _isParent = true;
            _selectedChildUserId = localStorageService.getSelectdChildUserId();
            _selectedSportsId = localStorage['_SelectedSportsId'];
        }

        $scope.sucess = '';
        var GetCountryList = function () {

            API.get("/Values/GetCountry", false).then(function (data) {

                $scope.GetCountryList = data;
                $scope.AcaDemicInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
                $scope.CountrySelectedIndexChange();
            });

        }

        GetCountryList();

        var getvisibilityMode = function (isInit) {
            API.get("/Values/GetVisibilityModes").then(function (data) {
                $scope.GetVisibilityModeList = data;
                if (isInit) { $scope.AcaDemicInfo.VisibilityMode = ($scope.GetVisibilityModeList.length > 0) ? $scope.GetVisibilityModeList[0].Id : ''; }
            });
        };

        //sGet State By Country ID
        $scope.CountrySelectedIndexChange = function () {

            API.get("/Values/GetState/" + $scope.AcaDemicInfo.CountryId).then(function (data) {
                $scope.StateListByCountryID = (data);
                $scope.AcaDemicInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
            });
        }

        var _CleanForm = function () {
            $scope.modelErrors = [];
            $scope.AcaDemicInfo = {};
            $scope.TitleName = "Add Academic Information ";
            $scope.AcaDemicInfo.AcademicInfoId = '0';
            $scope.AcaDemicInfo.CompletedYear = null,
            $scope.AcaDemicInfo.VisibilityMode = '1';
            $scope.AcaDemicInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
            $scope.AcaDemicInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
        };

        var GetAcademicInfoList = function () {

            var url = "/Profile/GetAcademicInfo";

            if (_isParent) {
                url = "/Profile/GetAcademicInfo?userId=" + _selectedChildUserId;
            }
            API.get(url, false).then(function (data) {
                if (data && data['Data']) {
                    $scope.AcademicInfoList = data['Data'];
                }

            });
        }

        GetAcademicInfoList();

        $scope.close = function () {
            _CleanForm();

        }

        $scope.AddAcademicInfo = function () {
            _CleanForm();
            getvisibilityMode(true);
            $scope.TitleName = "Add Academic Information";
            global.slideModalShow('#AcademicInformationSlider', '.page-header', 'M');
        }

        $scope.AcademicInformationSliderCloseBtn = function () {

            global.slideModalShow('#AcademicInformationSlider', '.page-header', 'M');
            $('#AcademicInformation.popupSlide').removeAttr('size');
        };


        $scope.AcademicInformationSliderCompExp = function () {

            global.slideModalMinMax('#AcademicInformationSlider', '.page-header', 'M');
        };

        $scope.SummitAademicInformation = function () {


            var isModelValid = true;
            if (_isParent)
                $scope.AcaDemicInfo.UserId = _selectedChildUserId;
            if (isModelValid) {
                API.post("/Profile/SaveAcademicInfo", JSON.stringify($scope.AcaDemicInfo)).then(function (data) {
                    $("#add-academics").modal('hide');
                    GetAcademicInfoList();
                    global.slideModalShow('#AcademicInformationSlider', '.page-header');
                    $('#AcademicInformation.popupSlide').removeAttr('size');

                });
            }


        };

        $scope.updateAcademicInfro = function (ObjAcademicInfo) {
            $scope.modelErrors = [];
            $scope.TitleName = "Edit Academic Information ";
            getvisibilityMode(false);
            angular.copy(ObjAcademicInfo, $scope.AcaDemicInfo);
            $(".error-msg").hide();
            //   $("#add-academics").modal('show');

            global.slideModalShow('#AcademicInformationSlider', '.page-header', 'M');

        };

        $scope.deleteAcademicInfo = function (AcademicInfoId) {

            if (confirm('Do you want to delete?')) {
                var url = '/Profile/DelAcademicInfo/' + AcademicInfoId;
                if (_isParent)
                    url = '/Profile/DelAcademicInfo/' + AcademicInfoId + '/' + _selectedChildUserId;
                API.delete(url).then(function (data) {
                    GetAcademicInfoList();
                });
            }
        }

    }]);

})(angular.module('PlayerModuleSPA'));
