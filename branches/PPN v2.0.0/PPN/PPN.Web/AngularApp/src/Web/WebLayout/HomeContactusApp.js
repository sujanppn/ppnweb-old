

(function () {

    var dependencies = [];


    var app = angular.module('HomeContactusApp', dependencies);

    app.controller("WebContactUsCtrl", ['$scope', '$http', '$window', function ($scope, $http, $window) {

        $scope._webContact = {
            Name: '',
            Email: '',
            Subject: '',
            Message: '',
            RecaptchaResponse: ''
        };

        var hideSuccessMessage = function () {
            setTimeout(function () {

                $('#contactUsSuccessMsgId').hide();

            }, 5000);
        };

        $scope.submitWebContactUsMessage = function (isValid) {
            $('#ContactUsLodingId').show();
            $('#contactUsErrorMessageId').hide();
            $scope._webContact.RecaptchaResponse = ($("#g-recaptcha-response") != undefined) ? $("#g-recaptcha-response").val() : '';
            if (!$scope._webContact.RecaptchaResponse) {
                $('#contactUsErrorMessageId').show();
                $('#contactUsMessageTextId').text("Verify that you are not robot!");
            }

            if ($scope._webContact.Name === '' || $scope._webContact.Email === '' || $scope._webContact.Subject === '' || $scope._webContact.Message === '') {
                return;
            }

            $http.post(apiURL + "/Values/DropMessage", JSON.stringify($scope._webContact)).then(function (data) {

                if (!data.data.IsError) {
                    $scope._webContact = {};

                    $('#contactUsSuccessMsgTextId').text(data.data.Message[0].Value);
                    $('#contactUsSuccessMsgId').show();
                    $window.grecaptcha.reset();
                    $('#contactUsErrorMessageId').hide();
                    $('#ContactUsLodingId').hide();
                    hideSuccessMessage();
                }
                else {
                    $('#contactUsMessageTextId').text(data.data.Message[0].Value);
                    $('#contactUsErrorMessageId').show();
                    $('#ContactUsLodingId').hide();
                    $('#contactUsSuccessMsgId').hide();
                }

            }, function (error, status) {
                //console.log(JSON.stringify(error));
                $('#contactUsMessageTextId').text(error.data.Message[0].Value);
                $('#contactUsErrorMessageId').show();
                $('#ContactUsLodingId').hide();
                $('#contactUsSuccessMsgId').hide();
            });
        };

    }]);

    app.controller("licenseAppCtrl", ['$scope', '$http', function ($scope, $http) {

        $scope._newLicense = {
            LicenseTypeId: 0,
            NoOfPlayers: 20,
            TotalPeriodInMonth: 1
        };
        $scope._netCost = 0;

        var licenseLookUp = {};
        $scope._listOfAdditionalProducts = [];

        var getGetPPNPackage = function () {
            $http.get(apiURL + "/License/GetPPNPackage/").success(function (data) {
                if (data && data.Data) {
                    $scope._listOfAdditionalProducts = data.Data;
                    setTimeout(function () {
                        $('#packageProductInfoId').show();
                    });
                }
            });
        }; getGetPPNPackage();

        $scope._selectedLicense = {};
        var getLicenseDescription = function () {
            $scope._selectedLicense = {};
            $http.get(apiURL + "/License/GetLicenseType/" + 'Coach').success(function (data) {
                if (data && data.Data) {
                    licenseLookUp = data.Data;
                    $scope._licenseSubTypeList = data.Data;
                    if ($scope._licenseSubTypeList.length) {
                        $scope._newLicense.LicenseTypeId = $scope._licenseSubTypeList[0].LicenseTypeId;
                        $scope._selectedLicense = $scope._licenseSubTypeList[0];
                        $scope._newLicense.TotalPeriodInMonth = 1;
                        if ($scope._selectedLicense.IsIntroductory) {
                            if ($scope._newLicense.NoOfPlayers > 0) {
                                $scope._netCost = $scope._selectedLicense.IntroductoryMonthlyFee;
                            }
                        } else {
                            $scope._netCost = ($scope._newLicense.NoOfPlayers * $scope._selectedLicense.MonthlyFeePerPlayer);
                        }

                    }
                }

            });
        }; getLicenseDescription();
        var selectedPackage = [];//{PPNPackageId:'',AmountMonthly:'',AmountYearly:'',SelectedAmount}
        $scope.calculateNetAmount = function () {
            if ($scope._newLicense.TotalPeriodInMonth === 1) {
                if ($scope._selectedLicense.IsIntroductory) {
                    if ($scope._newLicense.NoOfPlayers > 0) {
                        $scope._netCost = $scope._selectedLicense.IntroductoryMonthlyFee;
                    }
                } else {
                    $scope._netCost = ($scope._newLicense.NoOfPlayers * $scope._selectedLicense.MonthlyFeePerPlayer);
                }
            } else {
                if ($scope._selectedLicense.IsIntroductory) {
                    if ($scope._newLicense.NoOfPlayers > 0) {
                        $scope._netCost = $scope._selectedLicense.IntroductoryYearlyFee;
                    }
                } else {
                    $scope._netCost = ($scope._newLicense.NoOfPlayers * $scope._selectedLicense.YearlyFeePerPlayer);
                }
            }
            var productTotalAmt = 0;
            angular.forEach(selectedPackage, function (item, key) {
                productTotalAmt += ($scope._newLicense.TotalPeriodInMonth == 1 ? item.AmountMonthly : item.AmountYearly);
            });
            $scope._netCost += productTotalAmt;
        }

        $scope.getProductDtl = function (item, isChecked) {
            var data = global.getMatchedPropertyByProperty(selectedPackage, 'PPNPackageId', item.PPNPackageId, null);
            if (data == null && isChecked) {
                var model = {};
                model.PPNPackageId = item.PPNPackageId;
                model.SelectedAmount = $scope._newLicense.TotalPeriodInMonth == 1 ? item.MonthlyFee : item.YearlyFee;
                model.AmountMonthly = item.MonthlyFee;
                model.AmountYearly = item.YearlyFee;
                selectedPackage.push(model);
                $scope._netCost += model.SelectedAmount;
            } else {
                if (!isChecked) {
                    var index = global.getMatchedIndexByObject(selectedPackage, 'PPNPackageId', item.PPNPackageId);
                    if (index > -1) {
                        selectedPackage.splice(index, 1);
                        $scope._netCost -= ($scope._newLicense.TotalPeriodInMonth == 1 ? item.MonthlyFee : item.YearlyFee);
                    }
                }
            }
        };

        $('.period-btn').on('click', function () {
            $('.period-btn').removeClass('active');
            $(this).addClass('active');
        });

    }]);

})();