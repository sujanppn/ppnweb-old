

(function () {

	angular.module('PlayerModuleSPA')
		.controller('BioMeasurementCtrl', ['$scope', 'API', '$window', 'localStorageService', function ($scope, API, $window, localStorageService) {
			$scope._biometricInfo = {
				BioMeasurementId: 0,
				MeasurementDate: moment(new Date()).format('MM/DD/YYYY h:mm A'),
				//BodyWeight: null,
				//WeightUnitId: 10,
				HeightFt: null,
				HeightIn: null,
				HeightInInch: null,
				//BloodPressureSystolic: null,
				//BloodPressureDiastolic: null,
				//BodyFatPercentage: '',
				BioMeasurementViewModelList: [],
				UserId: 0
			}
			$window.document.title = "Biometric Measurement";
			$scope._biometricFieldName = {

				months: [
					{ Id: -1, Month: 'All Month', Value: 30 },
					{ Id: 1, Month: 'January', Value: 31 },
					{ Id: 2, Month: 'February', Value: 28 },
					{ Id: 3, Month: 'March', Value: 31 },
					{ Id: 4, Month: 'April', Value: 30 },
					{ Id: 5, Month: 'May', Value: 31 },
					{ Id: 6, Month: 'June', Value: 30 },
					{ Id: 7, Month: 'July', Value: 31 },
					{ Id: 8, Month: 'August', Value: 31 },
					{ Id: 9, Month: 'September', Value: 30 },
					{ Id: 10, Month: 'October', Value: 31 },
					{ Id: 11, Month: 'November', Value: 30 },
					{ Id: 12, Month: 'December', Value: 31 }
				],
				years: [
					{ Id: 2015, Value: 2015 },
					{ Id: 2016, Value: 2016 },
					{ Id: 2017, Value: 2017 },
					{ Id: 2018, Value: 2018 },
					{ Id: 2019, Value: 2019 },
				]
			}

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
			// end if parent

			var chartType = function () {
				$scope.chartTypeList = [
					{ Id: 'line', Value: 'Line Chart' },
					{ Id: 'bar', Value: 'Bar Chart' },
				];
			}
			//chartType();
			$scope.chartType = 'line';

			var getLastBiometric = function () {

				var url = '/PlayerSettings/GetCurrentBiometric';
				if (_isParent)
					url = '/PlayerSettings/GetCurrentBiometric?UserId=' + _selectedChildUserId;

				API.get(url).then(function (data) {

					if (data.Data.BioMeasurementViewModelList && data.Data.BioMeasurementViewModelList.length > 0) {
						$scope.lastBiometric = [];
						var len = data.Data.BioMeasurementViewModelList.length;
						var bpIndex, systolicData, diastolicData, categoryId, bpMeasurementDate;

						for (var i = 0; i < len; i++) {
							if (data.Data.BioMeasurementViewModelList[i].LookUpName === 'height') {
								data.Data.BioMeasurementViewModelList[i].HeightFt = parseInt(data.Data.BioMeasurementViewModelList[i].BioMeasurementValue / 12);
								data.Data.BioMeasurementViewModelList[i].HeightIn = parseInt(data.Data.BioMeasurementViewModelList[i].BioMeasurementValue % 12);

							}
							if (data.Data.BioMeasurementViewModelList[i].LookUpName === 'systolic') {
								systolicData = data.Data.BioMeasurementViewModelList[i].BioMeasurementValue;
								categoryId = data.Data.BioMeasurementViewModelList[i].BioCategoryId;
								bpMeasurementDate = data.Data.BioMeasurementViewModelList[i].MeasurementDate;
							}
							else if (data.Data.BioMeasurementViewModelList[i].LookUpName === 'diastolic') {
								diastolicData = data.Data.BioMeasurementViewModelList[i].BioMeasurementValue;
							}
							else {
								if (data.Data.BioMeasurementViewModelList[i].LookUpName === 'bloodpressure') {
									bpIndex = i;
								}
								$scope.lastBiometric.push(data.Data.BioMeasurementViewModelList[i]);
							}
						}
						if (systolicData != null) {
							var dsystolic = '';
							if (diastolicData != null) {
								dsystolic = ' / ' + diastolicData;
							}

							$scope.lastBiometric[bpIndex].BioMeasurementValue = systolicData + '' + dsystolic;
							$scope.lastBiometric[bpIndex].BioCategoryId = categoryId;
							$scope.lastBiometric[bpIndex].MeasurementDate = bpMeasurementDate;
						}
					}
					$scope.bioMeasurementGrid.dataSource.read();
				});
			};
			getLastBiometric();


			var getBioMeasurementCatagory = function () {
				API.get('/PlayerSettings/GetBioCatagoryList').then(function (data) {
					$scope.bioMeasurementCatagory = data.Data;
				});
			};

			getBioMeasurementCatagory();

			var getbiometricListFilterByFiledName = function (bioMeasurementId, year, month) {
				var url = "/PlayerSettings/GetMeasurementListFilterBiometriAttribute/" + bioMeasurementId + "/" + year + "/" + month;
				if (_isParent) {
					url = "/PlayerSettings/GetMeasurementListFilterBiometriAttribute/" + bioMeasurementId + "/" + year + "/" + month + "/" + _selectedChildUserId;
				}
				API.get(url).then(function (data) {
					$scope.biometricListFilterByFiledName = data.Data;
				});
			};

			$scope._getDetilsByFieldName = function (item) {
				chartType();
				$scope.chartType = ($scope.chartTypeList.length > 0) ? $scope.chartTypeList[0].Id : '';
				//console.log(item);
				$scope.DisplayName = item.MeasurementName;
				//$scope.year = ($scope._biometricFieldName.years.length > 0) ? $scope._biometricFieldName.years[0].Id : '';

				$scope.year = ($scope._biometricFieldName.years.length > 0) ? (new Date()).getFullYear() : '';
				$scope.month = ($scope._biometricFieldName.months.length > 0) ? $scope._biometricFieldName.months[0].Id : '';
				$scope.bioCategoryId = item.BioCategoryId;
				getbiometricListFilterByFiledName(item.BioCategoryId, $scope.year, $scope.month);
				global.slideModalShow('#biometricGraphSetting', '.page-header');
				//var chart = $("#chartType").data("kendoChart");
				//chart.options.series[0].type = $scope.chartType;
				//chart.refresh();
				biometricMeasurementChart();
			}
			$scope.selectByFieldName = function () {

				$scope.DisplayName = global.getMatchedPropertyByProperty($scope.bioMeasurementCatagory, "Id", $scope.bioCategoryId, "Name");
				if ($scope.DisplayName == 'Systolic') {
					$scope.DisplayName = "Blood Pressure";
				}
				getbiometricListFilterByFiledName($scope.bioCategoryId, $scope.year, $scope.month);
				biometricMeasurementChart();
			};
			$scope.cancelChart = function () {
				//var chart = $("#chartType").data("kendoChart");
				//chart.options.series[0].type = $scope.chartType;
				//chart.refresh();
				// $scope.chartType = ($scope.chartTypeList.length > 0) ? $scope.chartTypeList[0].Id : '';

			};


			var biometricMeasurementChart = function () {
				$scope.line = {
					title: {
						position: "bottom",
						text: "Biometric Measurement"
					},
					legend: {
						visible: true
					},
					chartArea: {
						background: "",
					},
					seriesDefaults: {
						labels: {
							visible: false,
							background: "transparent",
							template: "#= category #: #= value#"
						}
					},
					series: [{
						type: "line",
						field: "BioMeasurementValue",
						categoryField: "DisplayDateTimeFormate",
						testCatagory: "BioMeasurementDetailsId",
					}],
					tooltip: {
						visible: true,
						format: "{0}"
					}
				};
				$scope.bar = {
					title: {
						position: "bottom",
						text: "Biometric Measurement"
					},
					legend: {
						visible: true
					},
					chartArea: {
						background: ""
					},
					seriesDefaults: {
						labels: {
							visible: true,
							background: "transparent",
							template: "#= category #: #= value#"
						}
					},
					series: [{
						type: "line",
						field: "BioMeasurementValue",
						categoryField: "DisplayDateTimeFormate",
						testCatagory: "BioMeasurementDetailsId",
					}],
					tooltip: {
						visible: true,
						format: "{0}"
					}
				};
			};

			biometricMeasurementChart();

			$scope.SelectChartType = function () {
				var chart = $("#chartType").data("kendoChart");
				chart.options.series[0].type = $scope.chartType;
				chart.refresh();
			};

			$scope.biometricInfogGrid_kOptions = {
				dataSource: {
					schema: {
						data: function (data) {
							angular.forEach(data.BiometricInformationViewModelList, function (obj, key) {
								angular.forEach(obj.UserBiometrics, function (uObj, uKey) {
									if (uObj.LookUpName == "height" && uObj.BioMeasurementValue != 0 && uObj.BioMeasurementValue != null) {
										//var checkZeroVal = "'" + parseInt(uObj.BioMeasurementValue % 12) + '"'
										//if ((uObj.BioMeasurementValue % 12) == 0) {
										//    checkZeroVal = null;
										//}
										data.BiometricInformationViewModelList[key].UserBiometrics[uKey].BioMeasurementValue = parseInt(uObj.BioMeasurementValue / 12) + "'" + parseInt(uObj.BioMeasurementValue % 12) + '"';
									}
								});
							});
							return data['BiometricInformationViewModelList']; //$scope.bioMeasurementList;//
						},
						total: function (data) {
							return data['Pagination'].TotalRecords;//data;
						}
					},
					transport: {
						read: function (e) {
							var dir = "";
							var field = "";
							if (e.data.sort != undefined && e.data.sort[0] != undefined) {
								field = e.data.sort[0].field;
								dir = e.data.sort[0].dir;
							}

							var filterOptions = {
								Page: e.data.page,
								PageSize: e.data.pageSize,
								Direction: dir,
								Field: field,
								SearchText: "",
								UserId: 0
							};
							if (_isParent)
								filterOptions.UserId = _selectedChildUserId;
							API.getWithParams('/PlayerSettings/GetBiometricInformationList', filterOptions).then(function (data) {

								e.success(data.Data);

							});
						}
					},
					pageSize: 10,
					serverPaging: true,
					serverSorting: true
				},
				rowTemplate: kendo.template($("#biometricInfoTemplate").html()),
				sortable: true,
				pageable: true,
				pageable: {
					pageSize: 10,
					pageSizes: [10, 15, 20, 50]
				},
				columns: [{
					title: "DATE",
					field: "MeasurementDate",
					width: "18%"
				}, {
					title: "BIOMETRIC INFORMATION",
					field: "BioMeasurementValue",
					width: "44%"
				},
				//{
				//    title: "Mesured By",
				//    field: "UserId",
				//    width: "15%"
				//},
				{
					title: "ACTIONS",
					width: "20%"
				}]
			}

			//$scope.biometricInfogGrid_kOptions = biometricMeasurementList;
			$scope.cancleMeasurement = function () {
				$scope.bioMeasurementCatagory = [];
			};
			$scope._addBiometricInfo = function () {
				$scope._biometricInfo.BioMeasurementId = 0,
					$scope._biometricInfo.HeightFt = null,
					$scope._biometricInfo.HeightIn = null,
					$scope._biometricInfo.HeightInInch = null,
					getBioMeasurementCatagory();
				$scope._biometricInfo.MeasurementDate = moment(new Date()).format('MM/DD/YYYY h:mm A');
				$scope._biometricInfo.WeightUnitId = 10;
				global.slideModalShow('#biometricInfoSetting', '.page-header', 'M');

			};

			$scope._editBiometricInfo = function (item) {
				$scope._biometricInfo.HeightFt = null;
				$scope._biometricInfo.HeightIn = null;//
				$scope._biometricInfo.HeightInInch = null;
				// console.log(item);
				$scope.bioMeasurementCatagory = [];
				$scope._biometricInfo.MeasurementDate = moment(item.MeasurementDate).format('MM/DD/YYYY h:mm A');
				$scope._biometricInfo.BioMeasurementId = item.BioMeasurementId;
				angular.forEach(item.UserBiometrics, function (obj, key) {
					if (obj.LookUpName === 'height' && obj.BioMeasurementValue != null && obj.BioMeasurementValue != 0) {
						var str = obj.BioMeasurementValue;
						var res = str.split("'");
						var heightFt = res[0];
						var heightIn = res[1];
						$scope._biometricInfo.HeightFt = parseInt(heightFt)
						$scope._biometricInfo.HeightIn = parseInt(heightIn);
					}
					$scope.bioMeasurementCatagory.push({
						Id: obj.BioCategoryId,
						BioMeasurementDetailsId: obj.BioMeasurementDetailsId,
						Name: obj.MeasurementName,
						LookupName: obj.LookUpName,
						DisplayOrder: obj.DisplayOrder,
						Value: obj.BioMeasurementValue,
					})
				});
				$scope._biometricInfo.MeasurementDate = moment($scope._biometricInfo.MeasurementDate).format('MM/DD/YYYY h:mm A'),
					global.slideModalShow('#biometricInfoSetting', '.page-header', 'M');
			};

			$scope._saveBiometricInfo = function () {
				var isModelValid = true;
				$scope._biometricInfo.MeasurementDate = moment($scope._biometricInfo.MeasurementDate);
				$scope._biometricInfo.BioMeasurementId = $scope._biometricInfo.BioMeasurementId;

				$scope._biometricInfo.BioMeasurementViewModelList = [];
				angular.forEach($scope.bioMeasurementCatagory, function (obj, key) {
					if (obj.LookupName === 'height') {
						if ($scope._biometricInfo.HeightIn == null) {
							$scope._biometricInfo.HeightIn = 0;
						}
						$scope.value = (parseInt($scope._biometricInfo.HeightFt) * 12) + parseInt($scope._biometricInfo.HeightIn);
						if ($scope.value > 95) {
							$scope.value = 95;
						}
					}
					else if (obj.LookupName === 'wingspan' || obj.LookupName === 'handsize' || obj.LookupName === 'shoulderwidth') {
						if ($scope._biometricInfo.HeightInInch == null) {
							$scope._biometricInfo.HeightInInch = 0;
						}
						if (obj.LookupName === 'handsize' || obj.LookupName === 'shoulderwidth') {
							$scope.value = parseFloat(obj.Value);

						} else{
							$scope.value = parseInt(obj.Value);
						}
					}
					else {
						$scope.value = obj.Value
					}
					$scope._biometricInfo.BioMeasurementViewModelList.push({
						BioCategoryId: obj.Id,
						BioMeasurementValue: $scope.value,//obj.Value,
						LookUpName: obj.LookupName,
						Systolic: obj.Systolic,
						Diastolic: obj.Diastolic,
						BioMeasurementDetailsId: obj.BioMeasurementDetailsId,
						BioMeasurementId: obj.BioMeasurementId,
						MeasurementUnitId: obj.MeasurementUnitId,
					})
				});

				if (isModelValid) {
					if (_isParent)
						$scope._biometricInfo.UserId = _selectedChildUserId;

					API.post("/PlayerSettings/SaveBiometricInformation", JSON.stringify($scope._biometricInfo)).then(function (data) {
						global.slideModalShow('#biometricInfoSetting', '.page-header', 'M');
						getLastBiometric();
					});
				}
			}

			$scope._deleteBiometricInfo = function (bioMeasurementId) {
				if (confirm('Do you want to delete?')) {
					var url = "/PlayerSettings/DeleteBiometricInformation/" + bioMeasurementId;
					if (_isParent)
						url = "/PlayerSettings/DeleteBiometricInformation/" + bioMeasurementId + "/" + _selectedChildUserId;
					API.delete(url).then(function (data) {
						getLastBiometric();
					});
				}
			};


			//for biometric information setting slider 
			var expandState = false;

			$("#btnBiometricInfo1").click(function (e) {
				global.slideModalShow('#biometricInfoSetting', '.page-header', 'M');
			});
			$("#biometricInfoSettingCloseBtn").click(function (e) {
				global.slideModalShow('#biometricInfoSetting', '.page-header', 'M');
			});

			$('#biometricInfoSettingCompExp').click(function () {
				global.slideModalMinMax('#biometricInfoSetting', '.page-header', 'M');
			});

			$("#btnCancel").click(function (e) {
				global.slideModalShow('#biometricGraphSetting', '.page-header');
			});
			$("#biometricGraphSettingCloseBtn").click(function (e) {
				global.slideModalShow('#biometricGraphSetting', '.page-header');
			});

			$('#biometricGraphSettingCompExp').click(function () {
				global.slideModalMinMax('#biometricGraphSetting', '.page-header');
			});
		}]);

})();