(function (module) {
	module.controller('MyReservationCtrl', ['$scope', 'API', 'localStorageService', 'alertService', 'dialogService',
		function ($scope, API, localStorageService, alertService, dialogService) {

			var _orgId = localStorageService.getOrgId();

			var _currentLocationId = 0;
			$scope._myReservationList = [];
			$scope.TotalAmountUnpaid = 0;
			var getMyReservations = function (locationId) {

				_currentLocationId = locationId;
				$scope._myReservationList = [];
				var params = {
					OrganizationId: _orgId, // not used in sp
					LocationId: locationId
				};
				API.getWithParams("/Reservation/GetMyReservations", params, { ShowLoader: true }).then(function (data) {
					$scope._myReservationList = data.Data;
				});
			}

			var callbackFn;
			var returnReservationObj;

			var initSelectedLocation = function () {
				$scope._selectedLocation = "";
				$scope._selReservationId = "";
				$scope._selEventMetaId = "";
			}
			initSelectedLocation();
			// Checkbox select one at a time 
			$scope.updateSelection = function (position, entities) {
				angular.forEach(entities, function (subscription, index) {
					if (position != index)
						subscription.checked = false;
				});
			}

			$scope._payNowOption = function (revObj) {
				if (revObj.ReservationId) {
					var params = {
						ReservationId: revObj.ReservationId
					};
					API.getWithParams('/Reservation/GetReservationDetail', params, { ShowLoader: true }).then(function (data) {
						if (data = data.Data) {
							var inputObj = data;
						}
						$scope.$broadcast('openCreditCardInfoSlider', inputObj);
					});
				}
			};
			$scope.$on('eventEmitedName', function (event, data) {
				getMyReservations(_currentLocationId);
			});

			$scope.$on("openMyReservationSlider", function (e, params, callback) {
				_currentLocationId = 0;
				initSelectedLocation();

				if (!params.LocationId) {
					alertService.showDialog("Warning", "Please select a valid location.");
					return;
				}
				callbackFn = callback;
				$(".my-rev-chk").prop("checked", false);
				getMyReservations(params.LocationId);
				$scope._selectedLocation = params.Location;
				$scope._selReservationId = params.ReservationId;
				$scope._selEventMetaId = params.EventMetaId;
				global.slideModalShow('#myReservationSlider', '.page-header', 'L');
			});
			$scope.myReservationSliderOkBtn = function () {
				for (var i = 0; i < $scope._myReservationList.length; i++) {
					for (var j = 0; j < $scope._myReservationList[i].ReservationList.length; j++) {
						if ($("#myreservation" + $scope._myReservationList[i].ReservationList[j].ReservationId).prop("checked")) {
							returnReservationObj = $scope._myReservationList[i].ReservationList[j];
							returnReservationObj.StationName = $scope._myReservationList[i].StationName;
							returnReservationObj.StationId = $scope._myReservationList[i].StationId;
						}
					}
				}
				if (callbackFn) {
					callbackFn(returnReservationObj);
				}
				global.slideModalShow('#myReservationSlider', '.page-header', 'L');
				$('#myReservationSlider.popupSlide').removeAttr('size');
			};
			$scope.removeSchduledReservation = function () {
				if (!$scope._selReservationId) {
					return;
				}
				if ($scope._selEventMetaId) {
					var config = {
						DefaultSuccessMessage: "Reservation schedule removed successfully."
					};
					var params = {
						EventMetaId: $scope._selEventMetaId
					};

					API.post("/Scheduler/UnScheduleReservationFromEvent", params, config).then(function (data) {
						if (callbackFn) {
							callbackFn({ Remove: true });
						}
						global.slideModalShow('#myReservationSlider', '.page-header', 'L');
						$('#myReservationSlider.popupSlide').removeAttr('size');
					});
				}
				else {
					if (callbackFn) {
						callbackFn({ Remove: true });
					}
					global.slideModalShow('#myReservationSlider', '.page-header', 'L');
					$('#myReservationSlider.popupSlide').removeAttr('size');
				}
			}

			$scope.myReservationSliderCloseBtn = function () {
				global.slideModalShow('#myReservationSlider', '.page-header', 'L');
				$('#myReservationSlider.popupSlide').removeAttr('size');
			};
			$scope.myReservationSliderCompExp = function () {
				global.slideModalMinMax('#myReservationSlider', '.page-header');
			};

		}]);
})(angular.module('AdminCoachModuleSPA'));