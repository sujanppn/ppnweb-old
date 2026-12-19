
(function (module) {

	module.controller('ReportRankingActivityCtrl', ['$scope', 'API', function ($scope, API) {

		document.title = 'Activity Report';

		var isMobNTab = window.global.isTabOrMobile;
		$scope.isMobNTab = false;

		if (isMobNTab) {
			$scope.isMobNTab = true;
		}

		var _orgId = 0;
		if (localStorage._OrgId && localStorage._OrgId !== '0') {
			_orgId = parseInt(localStorage._OrgId);
		}

		var _seasonId = 0;
		if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
			_seasonId = parseInt(localStorage._OrgSeasonId);
		}

		$scope.filter = {
			OrganizationId: _orgId,
			FromDate: moment().subtract(30, "days").format("MM/DD/YYYY"),
			ToDate: moment().format("MM/DD/YYYY"),
			TimeZoneIdentifier: global.userTimezoneOffset,
			EventTypeLookUpName: "program",
			EventMetaId: "",
			IsSurvey: false,
			NumOfRow: 10,
			SelectedActivity: []
		};
		//filter.NumOfRow

		$scope._lookupActivity = [];
		$scope._lookupEvents = [];
		$scope._isFirstlookupEvents = true;


		$scope._avtivityReportList = [];

		$scope.getEventList = function () {

			$scope._lookupEvents = [];
			$scope.filter.EventMetaId = '';
			$scope._lookupActivity = [];
			$scope.filter.selectedActivity = '';
			$scope.filter.NumOfRow = 10;
			$scope._avtivityReportList = [];

			API.getWithParams('/report/EventListByFilter', $scope.filter, { ShowLoader: true }).then(function (data) {

				if (data.Data !== undefined && data.Data !== null) {
					$scope._lookupEvents = data.Data;
					$scope._isFirstlookupEvents = false;
				}

			}, function (res) {

			});

		};


		$scope.getActivityLookUP = function (item) {

			$scope._lookupActivity = [];
			var programTpId = global.getMatchedPropertyByProperty($scope._lookupEvents, "EventMetaId", item, "PBTemplateId");

			if (programTpId > 0) {
				API.get('/activitybuilder/GetActivityListByPBTemplateId/' + programTpId, { ShowLoader: true }).then(function (data) {
					$scope._lookupActivity = data.Data;
				});
			} else {

				alert('Program activity not assigned !');
			}

		};

		$scope._searchReports = function () {

			var resultArray = global.getListWithIdsByCheckIsCheckedTrue($scope._lookupActivity);
			var filterModel = {
				OrganizationId: _orgId,
				ActivityId: resultArray.toString(),
				NumOfRow: $scope.filter.NumOfRow,
				EventMetaId: $scope.filter.EventMetaId
			};

			API.getWithParams('/report/PlayerRankingActivityMeasurementReport', filterModel, { ShowLoader: true }).then(function (data) {
				if (data.Data !== undefined && data.Data !== null) {
					$scope._avtivityReportList = data.Data;
				}

			}, function (res) {

			});

		};

		//function nWin() {
		//	//var w = window.open();
		//	//var html = $("#toNewWindow").html();

		//	//$(w.document.body).html(html);
		//	//w.print();

		//	var divToPrint = document.getElementById('toNewWindow');
		//	var htmlToPrint = '' +
		//		'<style type="text/css">' +
		//		'table th, th {' +
		//		'border: 1px solid #ddd;' +
		//		'text-align: left' +
		//		'}' +
		//		'table{' +
		//		' border-collapse: collapse;' +
		//		'width: 100%;' +
		//		'}' +
		//		'th, td{' +
		//		'padding: 10px;' +
		//		'border: 1px solid #ddd;' +
		//		'}' +
		//		'</style>';
		//	htmlToPrint += divToPrint.outerHTML;
		//	newWin = window.open("");
		//	newWin.document.write(htmlToPrint);
		//	newWin.print();
		//	newWin.close();
		//};

        function PrintDiv() {
            var divToPrint = document.getElementById('toNewWindow');
            var popupWin = window.open('', '_blank');
            popupWin.document.open();
            popupWin.document.write('<html> <head><style>table{font-family: Roboto, "Helvetica Neue", Helvetica, Arial, sans-serif; width:100%;}table, th, td {border: 1px solid #e3e3e3;border-collapse: collapse;color: #4a4a4a;}th, td {padding: 10px;}th {text-align: left;} .activity-log-footer {position: absolute;bottom: 0; width: 100%;visibility:hidden;}}</style></head><body onload="window.print()"> ' + divToPrint.innerHTML + '   </html>');
            popupWin.document.close();
        }

		$scope.printReport = function () {
            PrintDiv(); // print issue in 'nWin' due to cache so new method  'PrintDiv' used
		};


	}]);

})(angular.module('AdminCoachModuleSPA'));