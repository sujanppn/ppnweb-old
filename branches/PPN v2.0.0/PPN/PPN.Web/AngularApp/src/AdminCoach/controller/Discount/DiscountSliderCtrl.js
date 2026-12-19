(function (module) {
	module.controller('DiscountSliderCtrl', ['$scope', 'API', '$compile', '$window', '$location', '$timeout', '$filter',
		function ($scope, API, $compile, $window, $location, $timeout, $filter) {

			var _orgId = 0;

			if (localStorage._OrgId && localStorage._OrgId !== '0') {
				_orgId = localStorage._OrgId;
			}

			setTimeout(function () {
				$scope.discountsGridOptions = {
					dataSource: {
						schema: {
							data: function (data) {

								$scope._discountList = [];
								var checkListCount = 0;
								var dataList = data["DiscountsList"];
								angular.forEach($scope._discountListPush, function (obj, key) {
									angular.forEach(dataList, function (dObj, key) {
										if (obj.DiscountId === dObj.DiscountId) {
											checkListCount = checkListCount + 1;
											setTimeout(function () {
												$('#discount' + obj.DiscountId).prop('checked', true);
											}, 200);
										}
									});
								});

								if (dataList.length === checkListCount) {
									$('#chkall_Discounts').prop('checked', true);
								}
								else {
									$('#chkall_Discounts').prop('checked', false);
								}
								$scope._discountList = dataList;

								return data["DiscountsList"] || [];
							},
							total: function (data) {
								return data["Pagination"].TotalRecords || 0;
							}
						},
						transport: {
							read: function (e) {

								var dir = "asc";
								var field = "";
								if (e.data.sort != undefined && e.data.sort[0] != undefined) {
									field = e.data.sort[0].field;
									dir = e.data.sort[0].dir;
								}

								$scope.filterOptions = {
									OrganizationId: _orgId,
									PageNumber: e.data.page,
									PageSize: e.data.pageSize,
									Dir: dir,
									Field: field
								}
								if (_orgId && _orgId != '0') {
									API.getWithParams('/Discount/GetOrgDiscount', $scope.filterOptions, true).then(function (data) {

										if (data !== undefined && data !== null) {
											e.success(data["Data"]);
										}
										else {
											e.success({ "Pagination": { TotalRecords: 0 }, "DiscountsList": [] });
										}

									}, function (err) {
										console.log(err);
										e.success({ "Pagination": { TotalRecords: 0 }, "DiscountsList": [] });
									});
								} else {
									e.success({ "Pagination": { TotalRecords: 0 }, "DiscountsList": [] });
								}

							}
						},
						pageSize: 25,
						serverPaging: true,
						serverSorting: true
					},
					rowTemplate: kendo.template($("#discountsRowTemplate").html()),
					sortable: true,
					pageable: {
						pageSize: 25,
						pageSizes: [25, 50, 75, 100],
						refresh: true,
						messages: {
							itemsPerPage: ""
						}
					},
					columns: [
						{
							headerTemplate: '<input type="checkbox" class="k-checkbox" id="chkall_Discounts" ng-click="handleSelectAllDiscounts()" ng-model="isAllDiscountChecked" /> <label class="k-checkbox-label" for="chkall_Discounts"></label>',
							width: 30
						}, {
							title: "Discount Code",
							field: "CouponCode",
							width: 100

						},
						{
							title: "Description",
							field: "DiscountName",
							width: 180

						}, {
							title: "Discount Amount",
							field: "DiscountAmount",
							width: 100
						}, {
							title: "Discount(%)",
							field: "DiscountPercentage",
							width: 80
						}, {
							title: "Discount Amount(Max)",
							field: "MaximumDiscountAmount",
							width: 130
						}, {
							title: "Start Date",
							field: "EffectiveDate",
							width: 90
						}, {
							title: "End Date",
							field: "EffectiveToDate",
							width: 90
						}, {
							title: "Limitation",
							field: "LimitationTimes",
							width: 70
						}, {
							title: "Action",
							width: 70
						}]
				};

			}, 1000);

			$scope.callDiscoutLstGrid = function () {

				try {
					$scope.discountsGrid.dataSource.read();
				} catch (e) {

				}
			};
			$scope.discountSliderCloseBtn = function () {
				global.slideModalShow('#discountSlider', '.page-header', 'L');
				$('#discountSlider.popupSlide').removeAttr('size');
			};

			$scope.discountSliderCompExp = function () {
				global.slideModalMinMax('#discountSlider', '.page-header');
			};


			// Discount list checkbox handlers
			$scope.$on("OpenDiscountSlider", function (evt, params) {
				if (params) {
					$scope.orginalDiscountList = angular.copy(params);
					$scope._discountListPush = angular.copy(params);
				}
				else {
					$scope.orginalDiscountList = [];
					$scope._discountListPush = [];
				}

				try {
					$scope.discountsGrid.dataSource.read();
				} catch (e) {

				}
				global.slideModalShow('#discountSlider', '.page-header', 'L');
			});


			$scope.$on("CallDiscoutnGrid", function (evt, params) {
				$scope.callDiscoutLstGrid();
			});

			$scope._discountListPush = [];
			$scope.orginalDiscountList = [];
			$scope._discountList = [];
			$scope.selectAllDiscounts = function () {

				var len = $scope._discountList.length;

				if ($('#chkall_Discounts').prop('checked') == true) {
					for (var i = 0; i < len; i++) {
						if (!global.getMatchedCountByProperty($scope._discountListPush, 'DiscountId', $scope._discountList[i].DiscountId)) {
							$scope._discountListPush.push({ DiscountId: $scope._discountList[i].DiscountId, DiscountName: $scope._discountList[i].DiscountName, CouponCode: $scope._discountList[i].CouponCode, index: $scope._discountList[i].DiscountId });
							$('#discount' + $scope._discountList[i].DiscountId).prop('checked', true);
						}
					}
				}
				else {
					var index = -1;
					for (var i = 0; i < len; i++) {

						angular.forEach($scope._discountListPush, function (obj, key) {
							angular.forEach($scope._discountList, function (dObj, key) {
								if (obj.DiscountId === dObj.DiscountId) {
									index = global.getMatchedIndexByObject($scope._discountListPush, 'DiscountId', obj.DiscountId)
									if (index > -1) {
										$scope._discountListPush.splice(index, 1);
									}
								}
							});
						});

						$('#discount' + $scope._discountList[i].DiscountId).prop('checked', false);
						$('#discount' + $scope._discountList[i].DiscountId).removeAttr('checked');
					}
				}
			};

			var uncheckAllDiscounts = function () {

				angular.forEach($scope._discountListPush, function (item, key) {
					$('#discount' + item.DiscountId).removeAttr('checked');
				});

				$scope._discountListPush = [];
				$scope.orginalDiscountList = [];
			};

			$scope.onSelectDiscount = function (item, isChecked) {

				var index = global.getMatchedIndexByObject($scope._discountListPush, 'DiscountId', item.DiscountId);
				if (isChecked) {
					if (index < 0) {
						$scope._discountListPush.push({ DiscountId: item.DiscountId, DiscountName: item.DiscountName, CouponCode: item.CouponCode, index: item.DiscountId });
					}
				}
				else {
					if (index >= 0) {
						$scope._discountListPush.splice(index, 1);
					}
				}
			};

			$scope.removeDiscount = function (item) {
				$scope.discountIdList = [];
				var index = global.getMatchedIndexByObject($scope._discountListPush, 'DiscountId', item.DiscountId)
				if (index >= 0) {
					$scope._discountListPush.splice(index, 1);
					$('#discount' + item.index).prop('checked', false);
				}
				angular.forEach($scope._discountListPush, function (obj, key) {
					$scope.discountIdList.push(obj.DiscountId)
				});
			};

			$scope.saveAllDiscount = function () {
				//add Invitees data in orginal invitees list here//     
				$scope.discountIdList = [];
				angular.forEach($scope._discountListPush, function (obj, key) {
					$scope.discountIdList.push(obj.DiscountId)
				});
				$scope.orginalDiscountList = angular.copy($scope._discountListPush);

				$scope.$emit("CopyDiscountCoupons", $scope.orginalDiscountList);

				setTimeout(function () {
					global.slideModalShow('#discountSlider', '.page-header', 'L');
				}, 500);
			};

			$scope.handleSelectAllDiscounts = function () {
				console.log($scope._discountList);
				console.log($scope._discountListPush);
				var len = $scope._discountList.length;
				if ($('#chkall_Discounts').prop('checked') == true) {
					for (var i = 0; i < len; i++) {
						if (!global.getMatchedCountByProperty($scope._discountListPush, 'DiscountId', $scope._discountList[i].DiscountId)) {
							$scope._discountListPush.push({ DiscountId: $scope._discountList[i].DiscountId, DiscountName: $scope._discountList[i].DiscountName, CouponCode: $scope._discountList[i].CouponCode, index: $scope._discountList[i].DiscountId });
							$('#discount' + $scope._discountList[i].DiscountId).prop('checked', true);
						}
					}
				}
				else {
					for (var i = 0; i < len; i++) {

						angular.forEach($scope._discountListPush, function (obj, key) {
							angular.forEach($scope._discountList, function (dObj, key) {
								if (obj.DiscountId === dObj.DiscountId) {
									var index = global.getMatchedIndexByObject($scope._discountListPush, 'DiscountId', obj.DiscountId)
									if (index >= 0) {
										$scope._discountListPush.splice(index, 1);
									}
								}

							});
						});

						$('#discount' + $scope._discountList[i].DiscountId).prop('checked', false);
						$('#discount' + $scope._discountList[i].DiscountId).removeAttr('checked');
					}
				}
			}

			$scope.editDiscountDetails = function (item) {
				$scope.$broadcast('callEditFunctionOfAddEditDiscountCtrl', { DiscountData: item });
			};
			global.sliderResize();

		}]);

})(angular.module('AdminCoachModuleSPA'));
