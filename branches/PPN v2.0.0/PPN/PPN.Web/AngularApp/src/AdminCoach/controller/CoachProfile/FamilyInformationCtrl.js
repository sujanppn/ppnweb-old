
(function (module) {

    module.controller('FamilyInformationCtrl', ['$scope', 'API', function ($scope, API) {
        var userTimezone = new Date().getTimezoneOffset() * (-1);
        $scope.CoachFamilyInfo = {
            FamilyInfoId: '0',
            FirstName: '',
            LastName: '',
            Email: '',
            CellNumber: '',
            RelationId: '',
            IsEmergencyContact: false,
            EmergencyPriority: '',
            Address2: '',
            Address1: '',
            City: '',
            StateId: '',
            ZipCode: '',
            CountryId: '',
            PhoneNumber: ''
        };



        API.get("/Relation").then(function (data) {
            $scope.GetRelationList = data;
            $scope.CoachFamilyInfo.RelationId = ($scope.GetRelationList.length > 0) ? $scope.GetRelationList[0].Id : '';
        });


        $scope.AddForm = function () {

            $scope.TitleName = "Add Family Member";
            _CleanForm();
            /// $("#add-fam").modal('show');
            global.slideModalShow('#familyInformationSlider', '.page-header', 'S');

        }

        $scope.familyInformationSliderCloseBtn = function () {
            global.slideModalShow('#familyInformationSlider', '.page-header', 'S');
            $('#familyInformationSlider.popupSlide').attr('size', '');
        }

        $scope.familyInformationSliderCompExp = function () {
            global.slideModalMinMax('#familyInformationSlider', '.page-header', 'S');

        }


        var _CleanForm = function () {
            $scope.modelErrors = [];
            $scope.CoachFamilyInfo = {};
            $scope.CoachFamilyInfo.CoachFamilyInfoId = '0';
            $scope.CoachFamilyInfo.RelationId = ($scope.GetRelationList.length > 0) ? $scope.GetRelationList[0].Id : '';
            $scope.CoachFamilyInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
            $scope.CoachFamilyInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
        };

        var GetCoachFamilyInfolist = function () {
            API.get("/CoachProfile/GetFamilyInfo").then(function (data) {
                if (data && data['Data']) {
                    $scope.CoachFamilyInfolist = data['Data'];
                }
            });
        }

        $scope.close = function () {
            $scope.modelErrors = [];
            _CleanForm();

        }

        GetCoachFamilyInfolist();

        //sGetContries

        var GetCountryList = function () {
            API.get("/Values/GetCountry").then(function (data) {

                $scope.GetCountryList = data;
                $scope.CoachFamilyInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
                $scope.CountrySelectedIndexChange();
            });
        }


        //sGet State By Country ID
        $scope.CountrySelectedIndexChange = function () {

            API.get("/Values/GetState/" + $scope.CoachFamilyInfo.CountryId).then(function (data) {

                $scope.StateListByCountryID = (data);
                $scope.CoachFamilyInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
            });
        }
        //sGet Relationship
        GetCountryList();
        $scope.SummitCoachFamilyInfo = function () {

            var isModelValid = true;
            if (isModelValid) {
                if ($scope.CoachFamilyInfo.IsEmergencyContact == true) {
                    $scope.CoachFamilyInfo.EmergencyPriority = '1';
                }
                else {
                    $scope.CoachFamilyInfo.EmergencyPriority = '2';
                }

                if ($scope.CoachFamilyInfo.CellNumber) {
                    $scope.CoachFamilyInfo.CellNumber = global.removeSpecialCharsFromNumber($scope.CoachFamilyInfo.CellNumber);
                }

                API.post("/CoachProfile/SaveFamilyInfo", JSON.stringify($scope.CoachFamilyInfo)).then(function (data) {
                    //    $("#add-fam").modal('hide');
                    GetCoachFamilyInfolist();
                    global.slideModalShow('#familyInformationSlider', '.page-header', 'S');
                    $('#familyInformationSlider.popupSlide').attr('size', '');

                });
            }

        };

        $scope.updateCoachFamilyInfo = function (ObjCoachFamilyInfo) {

            $scope.TitleName = "Edit Family Information";
            angular.copy(ObjCoachFamilyInfo, $scope.CoachFamilyInfo);
            global.slideModalShow('#familyInformationSlider', '.page-header', 'S');

            //  $("#add-fam").modal('show');
        }

        $scope.deleteCoachFamilyInfo = function (FamilyInfoId) {

            if (confirm('Do you want to delete?')) {

                API.delete("/CoachProfile/DelFamilyInfo/" + FamilyInfoId).then(function (data) {
                    GetCoachFamilyInfolist();

                });
            }
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));
