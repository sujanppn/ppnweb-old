
(function (module) {


    module.controller('FamilyInformationCtrl', ['$scope', 'API', 'localStorageService', function ($scope, API, localStorageService) {

        $scope.FamilyInfo = {
            FamilyInfoId: 0,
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
            PhoneNumber: '',
            UseAsGuardian: false,
            AllowManageProfile: false,
            ReceiveNotification: false,
            UserId: 0
        };
        $scope.isReceiveNotification = false;
        var oldFamilyInfo = {};


        //if parent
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
        //end if parent

        API.get("/Relation/GetWithReceiveNotification").then(function (data) {
            $scope.GetRelationList = data['Data'];
            $scope.FamilyInfo.RelationId = ($scope.GetRelationList.length > 0) ? $scope.GetRelationList[0].Id : '';
            setHideShowReceiveNotification();
        });

        var setHideShowReceiveNotification = function () {
            var isChecked = global.getMatchedPropertyByProperty($scope.GetRelationList, "Id", $scope.FamilyInfo.RelationId, "IsChecked");
            if (isChecked) {
                $scope.isReceiveNotification = true;
            } else {

                $scope.isReceiveNotification = false;
                $scope.FamilyInfo.ReceiveNotification = false;
            }
        };

        $scope.changeOnRelation = function () {
            setHideShowReceiveNotification();
        }

        $scope.AddForm = function () {
            $scope.TitleName = "Add Family Member";
            _CleanForm();
            global.slideModalShow('#FamilyInformationSlider', '.page-header');
        };

        $scope.FamilyInformationSliderCloseBtn = function () {
            global.slideModalShow('#FamilyInformationSlider', '.page-header');
            $('#FamilyInformationSlider.popupSlide').attr('size', '');
        };

        $scope.FamilyInformationSliderCompExp = function () {

            global.slideModalMinMax('#FamilyInformationSlider', '.page-header');
        };

        var _CleanForm = function () {
            $scope.modelErrors = [];
            $scope.FamilyInfo.FamilyInfoId = 0;
            $scope.FamilyInfo = {};
            //$scope.FamilyInfo.FirstName = '';
            //$scope.FamilyInfo.LastName = '';
            //$scope.FamilyInfo.Email = '';
            //$scope.FamilyInfo.CellNumber = '';
            //$scope.FamilyInfo.EmergencyPriority = '';
            //$scope.FamilyInfo.Address2 = '';
            //$scope.FamilyInfo.Address1 = '';
            //$scope.FamilyInfo.City = '';
            //$scope.FamilyInfo.ZipCode = '';
            $scope.FamilyInfo.PhoneNumber = '';
            $scope.FamilyInfo.RelationId = ($scope.GetRelationList.length > 0) ? $scope.GetRelationList[0].Id : '';
            $scope.FamilyInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
            $scope.FamilyInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
        };

        var GetFamilyInfolist = function () {

            var url = "/Profile/GetFamilyInfo";
            if (_isParent)
                url = "/Profile/GetFamilyInfo" + "?userId=" + _selectedChildUserId;
            API.get(url).then(function (data) {
                if (data && data['Data']) {
                    $scope.FamilyInfolist = data['Data'];
                }
            });
        }

        $scope.close = function () {
            $scope.modelErrors = [];
            _CleanForm;
            // GetFamilyInfolist();
        }

        GetFamilyInfolist();

        //sGetContries

        var GetCountryList = function () {
            API.get("/Values/GetCountry").then(function (data) {
                $scope.GetCountryList = data;
                $scope.FamilyInfo.CountryId = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
                $scope.CountrySelectedIndexChange();
            });
        }


        //sGet State By Country ID
        $scope.CountrySelectedIndexChange = function () {
            API.get("/Values/GetState/" + $scope.FamilyInfo.CountryId).then(function (data) {
                $scope.StateListByCountryID = (data);
                $scope.FamilyInfo.StateId = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
            });
        }

        var _saveChildViewModel = {};
        //sGet Relationship
        GetCountryList();
        $scope.SummitFamilyInfo = function () {

            var isModelValid = true;
            if (isModelValid) {
                if ($scope.FamilyInfo.IsEmergencyContact == true) {
                    $scope.FamilyInfo.EmergencyPriority = '1';
                }
                else {
                    $scope.FamilyInfo.EmergencyPriority = '2';
                }
                if ($scope.FamilyInfo.CellNumber) {
                    $scope.FamilyInfo.CellNumber = global.removeSpecialCharsFromNumber($scope.FamilyInfo.CellNumber);
                }

                if (_isParent)
                    $scope.FamilyInfo.UserId = _selectedChildUserId;

                API.post("/Profile/SaveFamilyInfo", JSON.stringify($scope.FamilyInfo)).then(function (data) {

                    global.slideModalShow('#FamilyInformationSlider', '.page-header');
                    $('#FamilyInformationSlider.popupSlide').attr('size', '');

                    if (($scope.FamilyInfo.AllowManageProfile && !_isParent) && (!$scope.FamilyInfo.FamilyInfoId)) {
                        console.log('insert case');
                        _sendRequestToUserToJoinAsParent();
                    } else {
                        // in update select "AllowManageProfile=true";
                        if (oldFamilyInfo.AllowManageProfile == false && $scope.FamilyInfo.AllowManageProfile) {
                            console.log('Update case 1 true then false');
                            _sendRequestToUserToJoinAsParent();
                        }
                        //in update select "AllowManageProfile=false";
                        if (oldFamilyInfo.AllowManageProfile && $scope.FamilyInfo.AllowManageProfile == false) {
                            //remove mapped Parent.
                            console.log('Update case false then true');
                            _removeParentMapped($scope.FamilyInfo.Email);
                        }
                    }
                    _CleanForm();
                    GetFamilyInfolist();
                });
            }
        };


        var _removeParentMapped = function (emailId) {

            API.get("/Parent/RemoveParentMapped/" + emailId).then(function (data) {

            });
        };

        var _sendRequestToUserToJoinAsParent = function () {

            var _saveParentViewModel = {};
            _saveParentViewModel.RequestFrom = 'player';
            _saveParentViewModel.FirstName = $scope.FamilyInfo.FirstName;
            _saveParentViewModel.LastName = $scope.FamilyInfo.LastName;
            _saveParentViewModel.Email = $scope.FamilyInfo.Email;

            API.post("/Parent/SendRequestToParentByPlayer", _saveParentViewModel).then(function (data) {
                // getParentList();
                // $scope.AddParentSliderCloseBtn();
            });
        };



        $scope.checkAlsoInUseAsGuardian = function (value) {
            if (value) {
                $scope.FamilyInfo.UseAsGuardian = true;
            }
        };



        $scope.updateFamilyInfo = function (ObjFamilyInfo) {
            $scope.TitleName = "Edit Family Information";
            $scope.FamilyInfo = {};
            oldFamilyInfo = {};

            angular.copy(ObjFamilyInfo, oldFamilyInfo);
            angular.copy(ObjFamilyInfo, $scope.FamilyInfo);

            //$("#add-fam").modal('show');

            setHideShowReceiveNotification();

            global.slideModalShow('#FamilyInformationSlider', '.page-header');
        }

		$scope.deleteFamilyInfo = function (item) {
			if (confirm('Do you want to delete?')) {
				var url = "/Profile/DelFamilyInfo/" + item.FamilyInfoId;
                if (_isParent)
					url = "/Profile/DelFamilyInfo/" + item.FamilyInfoId + '/' + _selectedChildUserId;
				API.delete(url).then(function (data) {
					GetFamilyInfolist();
					if (item.UseAsGuardian == true && item.AllowManageProfile == true) {
						_removeParentMapped(item.Email);
					}
                });
            }
        }
    }]);

})(angular.module('PlayerModuleSPA'));


