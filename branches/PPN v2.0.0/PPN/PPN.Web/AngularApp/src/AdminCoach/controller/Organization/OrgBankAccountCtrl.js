

(function (module) {

    module.controller('OrgBankAccountCtrl', ['$scope', 'API', '$location', function ($scope, API, $location) {

        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }
        var _userId = localStorage['_UserId'];
        $scope._bankAccList = [];
        $scope._bankAcc = {};

        var getBankAccList = function () {
            API.get('/organization/GetBankAccountList?orgId=' + _orgId).then(function (data) {
                $scope._bankAccList = data.Data;
            });
        };

        $scope.getBankAccList = function (e) {
            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
                getBankAccList();
            }
            else {
                $("#accordion").hide();
            }
        };

        $scope.addBankAcc = function () {
            $scope._bankAcc = {
                BankAccountId: 0,
                AccountName: '',
                AccountNumber: '',
                RoutingNumber: '',
                BankName: '',
                Address: '',
                CountryId: 0,
                StateId: 0,
                City: '',
                ZipCode: '',
                PhoneNumber: '',
                OrganizationId: _orgId
            };
            $scope.accTitle = 'Add Bank Account';
            getCountryList();
            global.slideModalShow('#OrgBankAccSlider', '.page-header', 'S');
        };

        $scope.OrgBankAccSliderCloseBtn = function () {
            global.slideModalShow('#OrgBankAccSlider', '.page-header', 'S');
            $('#OrgBankAccSlider.popupSlide').attr('size', '');
        }

        $scope.OrgBankAccSliderCompExp = function () {
            global.slideModalMinMax('#OrgBankAccSlider', '.page-header', 'S');
        };

        $scope.saveBankAcc = function () {
            if ($scope._bankAcc.PhoneNumber) {
                $scope._bankAcc.PhoneNumber = global.removeSpecialCharsFromNumber($scope._bankAcc.PhoneNumber);
            }
            API.post('/organization/UpdateBankAccount', JSON.stringify($scope._bankAcc)).then(function (data) {
                getBankAccList();
                $scope._bankAcc = {};
                global.slideModalShow('#OrgBankAccSlider', '.page-header', 'S');
                $('#OrgBankAccSlider.popupSlide').attr('size', '');
            });
        };

        $scope.editBankAcc = function (acc) {
            $scope.accTitle = 'Edit Bank Account Details';
            $scope._bankAcc = {};
            angular.copy(acc, $scope._bankAcc);
            //$scope._bankAcc.OrganizationId = _orgId;
            global.slideModalShow('#OrgBankAccSlider', '.page-header', 'S');
            getCountryList();
        }

        $scope.deleteBankAcc = function (accId) {
            if (confirm('Do you want to delete?')) {
                API.delete('/organization/DeleteBankAccount/' + accId).then(function (data) {
                    getBankAccList();
                });
            }
        }

        $scope.countryList = [];
        $scope.stateList = [];

        var getCountryList = function () {
            API.get("/Values/GetCountry").then(function (data) {
                $scope.countryList = data;
                $scope._bankAcc.CountryId = ($scope.countryList.length > 0) ? $scope.countryList[0].Id : '';
                $scope.onSelectedCountryChange($scope._bankAcc.CountryId);
            });
        }

        $scope.onSelectedCountryChange = function (countryId) {
            if (!countryId) {
                return;
            }
            API.get("/Values/GetState/" + countryId).then(function (data) {
                $scope.stateList = data;
                $scope._bankAcc.StateId = ($scope.stateList.length > 0) ? $scope.stateList[0].Id : '';
            });
        }

    }]);

})(angular.module('AdminCoachModuleSPA'));