(function (module) {
	module.controller('PPPFamilyInformationCtrl', ['$scope', 'API', 'blockUI', '$timeout', '$window', '$location', function ($scope, API, blockUI, $timeout, $window, $location) {
		var _orgId = 0;
		if (localStorage._OrgId > 0 && localStorage._OrgId != undefined) {
			_orgId = localStorage._OrgId;
		}
		$scope.requestedUserId = '';

		$scope.FamilyInfo = {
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
			PhoneNumber: '',
			UseAsGuardian: false,
			AllowManageProfile: false,
			ReceiveNotification: false,
			OrgId: '',
			UserId: ''

		};
		$scope.isReceiveNotification = false;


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
			$('#FamilyInformationSlider').appendTo($('#FamilyInfoAppendId'));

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
			$scope.FamilyInfo.FamilyInfoId = '0';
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
			$scope.requestedUserId = '';
			$scope.requestedUserId = $scope.$parent.currentPlayerId;
			var OrgIdUserIdModel = {
				OrgId: _orgId,
				UserId: $scope.requestedUserId
			};
			API.getWithParams("/Profile/GetFamilyInfo", OrgIdUserIdModel).then(function (data) {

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
		//sGet Relationship

		$scope.SummitFamilyInfo = function () {

			var isModelValid = true;
			if (isModelValid) {
				if ($scope.FamilyInfo.IsEmergencyContact == true) {
					$scope.FamilyInfo.EmergencyPriority = '1';
				}
				else {
					$scope.FamilyInfo.EmergencyPriority = '2';
				}
				$scope.FamilyInfo.OrgId = _orgId;
				$scope.FamilyInfo.UserId = $scope.requestedUserId;


				API.post("/Profile/SaveFamilyInfo", JSON.stringify($scope.FamilyInfo)).then(function (data) {
					//  $("#add-fam").modal('hide');
					global.slideModalShow('#FamilyInformationSlider', '.page-header');
					$('#FamilyInformationSlider.popupSlide').attr('size', '');

					_CleanForm();
					GetFamilyInfolist();
				});
			}
		};

		$scope.updateFamilyInfo = function (ObjFamilyInfo) {

			$scope.TitleName = "Edit Family Information";
			$scope.FamilyInfo = {};
			angular.copy(ObjFamilyInfo, $scope.FamilyInfo);
			//$("#add-fam").modal('show');
			setHideShowReceiveNotification();
			global.slideModalShow('#FamilyInformationSlider', '.page-header');
			$('#FamilyInformationSlider').appendTo($('#FamilyInfoAppendId'));
		}

		$scope.deleteFamilyInfo = function (familyinfoId) {
			if (confirm('Do you want to delete?')) {
				API.delete("/Profile/DelFamilyInfo/" + familyinfoId).then(function (data) {
					GetFamilyInfolist();
				});
			}
		}


		$scope.PPPFamilyInfoInit = function () {
			$scope.requestedUserId = '';
			$scope.requestedUserId = $scope.$parent.currentPlayerId;
			GetFamilyInfolist();
			GetCountryList();
		};

	}]);

})(angular.module('PlayerPublicProfileModule'));