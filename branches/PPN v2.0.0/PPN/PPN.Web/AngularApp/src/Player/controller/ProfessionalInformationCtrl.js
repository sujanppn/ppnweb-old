
(function (module) {


    module.controller('ProfessionalInformationCtrl', ['$scope', 'API', 'localStorageService', function ($scope, API, localStorageService) {

        $scope.ProfessionlInfo = {
            AgentId: '0',
            AgentFirstName: '',
            AgentLastName: '',
            Email: '',
            AgentCompany: '',
            CellNumber: '',
            PhoneNumber: '',
            IsCurrentAgent: 'false',
            VisibilityMode: '1',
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


        var _CleanForm = function () {
            $scope.TitleName = "Add Professional Contact ";
            $scope.modelErrors = [];
            $scope.ProfessionlInfo = {};
            $scope.ProfessionlInfo.IsCurrentAgent = 'false';
            $scope.ProfessionlInfo.VisibilityMode = "1";
            $scope.ProfessionlInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
            $scope.ProfessionlInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
        }

        //sGetContries
        var GetCountryList = function () {
            API.get("/Values/GetCountry", false).then(function (data) {
                $scope.GetCountryList = data;
                $scope.ProfessionlInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
                $scope.CountrySelectedIndexChange();
            });
        }


        //sGet State By Country ID
        $scope.CountrySelectedIndexChange = function () {

            API.get("/Values/GetState/" + $scope.ProfessionlInfo.CountryId, false).then(function (data) {
                $scope.StateListByCountryID = (data);
                $scope.ProfessionlInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
            });
        }


        var GetProfessionInfoList = function () {

            var url = "/Profile/GetUserAgent";
            if (_isParent) {
                url = "/Profile/GetUserAgent" + "?userId=" + _selectedChildUserId;
            }
            API.get(url).then(function (data) {

                if (data && data['Data']) {
                    $scope.GetProfessionInfo = data['Data'];
                }

            });
        }
        GetProfessionInfoList();
        GetCountryList();

        $scope.close = function () {
            _CleanForm();

        }

        $scope.AddProfessionalInformation = function () {
            _CleanForm();
            global.slideModalShow('#PersonalContactSlider', '.page-header', 'M');
        }


        $scope.PersonalContactSliderCloseBtn = function () {

            global.slideModalShow('#PersonalContactSlider', '.page-header', 'M');
            $('#PersonalContactSlider.popupSlide').removeAttr('size');

        };

        $scope.PersonalContactSliderCompExp = function () {
            global.slideModalMinMax('#PersonalContactSlider', '.page-header', 'M');
        };

        $scope.summitProfessionalInfo = function () {
            var isModelValid = true;
            if (isModelValid) {

                if ($scope.ProfessionlInfo.PhoneNumber) {
                    $scope.ProfessionlInfo.PhoneNumber = global.removeSpecialCharsFromNumber($scope.ProfessionlInfo.PhoneNumber);
                }
                if (_isParent)
                {
                    $scope.ProfessionlInfo.UserId = _selectedChildUserId;
                }

                API.post("/Profile/SaveUserAgent", JSON.stringify($scope.ProfessionlInfo)).then(function (data) {
                    // $("#add-pcontact").modal('hide');
                    GetProfessionInfoList();
                    global.slideModalShow('#PersonalContactSlider', '.page-header', 'M');
                    $('#PersonalContactSlider.popupSlide').removeAttr('size');
                });
            }
        }

        $scope.updateProfessionalInfo = function (ObjProfessionalInfro) {
            $scope.modelErrors = [];
            $scope.TitleName = "Edit Professional Contact";
            angular.copy(ObjProfessionalInfro, $scope.ProfessionlInfo);
            // $("#add-pcontact").modal('show');
            global.slideModalShow('#PersonalContactSlider', '.page-header', 'M');
        }

        $scope.deletePersCont = function (UserAgentId) {
            if (confirm('Do you want to delete?')) {
                API.delete('/Profile/DelUserAgent/' + UserAgentId).then(function (data) {
                    GetProfessionInfoList();
                });
            }
        }
        global.sliderResize();
    }]);

})(angular.module('PlayerModuleSPA'));

