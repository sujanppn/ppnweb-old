(function (module) {

	module.controller('PPPAddressCtrl', ['$scope', 'API', 'blockUI', '$timeout', '$window', '$location', function ($scope, API, blockUI, $timeout, $window, $location) {

		var _orgId = 0;
		if (localStorage._OrgId > 0 && localStorage._OrgId != undefined) {
			_orgId = localStorage._OrgId;
		}
		$scope.requestedUserId = '';
		var userTimezone = new Date().getTimezoneOffset() * (-1);
		$scope.PerAdd = {
			AddressId: '0',
			StreetNumber: '',
			StreetAddress: '',
			ApartmentSuite: '',
			City: '',
			StateProvince: '',
			ZipPostalCode: '',
			Country: '',
			AddressTypeId: '',
			AddressType: '',
			UserId: '',
			OrgId: ''
		};


		$scope.UserTypeList = [];
		$scope.GetCountryList = [];
		var GetCountryList = function () {

			API.get("/Values/GetCountry", false).then(function (data) {
				$scope.GetCountryList = data;
				$scope.PerAdd.Country = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
				$scope.CountrySelectedIndexChange();
			});
		}
		//sGet State By Country ID
		$scope.CountrySelectedIndexChange = function () {
			API.get("/Values/GetState/" + $scope.PerAdd.Country).then(function (data) {

				$scope.StateListByCountryID = (data);
				$scope.PerAdd.StateProvince = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
			});
		}



		var getUserAddress = function () {
			$scope.requestedUserId = '';
			$scope.requestedUserId = $scope.$parent.currentPlayerId;

			var OrgIdUserIdModel = {
				OrgId: _orgId,
				UserId: $scope.requestedUserId
			};

			API.getWithParams("/Profile/GetUserAddress_v2", OrgIdUserIdModel, false).then(function (data) {

				if (data && data['Data']) {
					$scope.GetUserAddressList = data['Data'];
				}

			});
		};

		var GetAddressTypeList = function () {

			API.get("/Values/GetAddressType", false).then(function (data) {
				$scope.UserTypeList = data;
				$scope.PerAdd.AddressTypeId = ($scope.UserTypeList.length > 0) ? $scope.UserTypeList[0].Id : '';
			});
		};


		var _CleanForm = function () {
			$scope.modelErrors = [];
			$scope.PerAdd.TitleName = "Add New Address";
			$scope.PerAdd.AddressId = '0',
				$scope.PerAdd = {};
			$scope.PerAdd.Country = ($scope.GetCountryList.length > 0) ? $scope.GetCountryList[0].Id : '';
			$scope.PerAdd.StateProvince = ($scope.StateListByCountryID.length > 0) ? $scope.StateListByCountryID[0].Id : '';
			$scope.PerAdd.AddressTypeId = ($scope.UserTypeList.length > 0) ? $scope.UserTypeList[0].Id : '';
		};

		$scope.AddForm = function () {
			$scope.currentPlayerId = '';
			$scope.currentPlayerId = $scope.$parent.currentPlayerId;
			_CleanForm();
			$scope.TitleName = "Add Address ";
			global.slideModalShow('#AdressSlider', '.page-header', 'S');
			$('#AdressSlider').appendTo($('#addressAppendId'));
			//setTimeout(function () {

			//});

		};

		$scope.AdressSliderCloseBtn = function () {

			global.slideModalShow('#AdressSlider', '.page-header', 'S');
			$('#AdressSlider.popupSlide').attr('size', '');
		};

		$scope.AdressSliderCompExp = function () {

			global.slideModalMinMax('#AdressSlider', '.page-header', 'S');
		};

		$scope.close = function () {
			_CleanForm();
			// getUserAddress();
		};


		$scope.SummitPerAddress = function () {
			var isModelValid = true;

			$scope.PerAdd.UserId = $scope.currentPlayerId;
			$scope.PerAdd.OrgId = _orgId;


			if (isModelValid) {
				API.post("/Profile/SaveUserAddress", JSON.stringify($scope.PerAdd)).then(function (data) {
					// $scope.sucess = 'Your Request Success';
					$("#add-address").modal('hide');
					_CleanForm();
					getUserAddress();
					global.slideModalShow('#AdressSlider', '.page-header', 'L');
					$('#AdressSlider.popupSlide').attr('size', '');

				});
			}
		};

		$scope.updateUserAddress = function (ObjAddress) {
			$scope.TitleName = "Edit  Address ";
			$scope.PerAdd = {};
			angular.copy(ObjAddress, $scope.PerAdd);
			$(".error-msg").hide();
			global.slideModalShow('#AdressSlider', '.page-header', 'S');
			$('#AdressSlider').appendTo($('#addressAppendId'));

		};

		$scope.deleteUserAddress = function (addressId) {

			if (confirm('Do you want to delete?')) {

				API.delete("/Profile/DelUserAddress/" + addressId).then(function (data) {
					getUserAddress();

				});
			}
		}

		$scope.InitPPNAddress = function () {
			GetCountryList();
			GetAddressTypeList();
			getUserAddress();
		};

	}]);

})(angular.module('PlayerPublicProfileModule'));