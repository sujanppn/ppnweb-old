(function (module) {

    module.controller('MvPaymentCtrl', ['$scope', '$routeParams', 'API', '$compile', '$location', '$timeout', '$filter', '$interval',
        'CommonLookupService', 'sharedDataService', 'groupEventDataService',
        function ($scope, $routeParams, API, $compile, $location, $timeout, $filter, $interval, CommonLookupService, sharedDataService, groupEventDataService) {
        
        // Get the modal
        var modal = document.getElementById('myModalAlert');
        // Get the button that opens the modal
        var btn = document.getElementById("myBtn");
        // Get the <span> element that closes the modal
        var span = document.getElementsByClassName("closeAlert")[0];
        // When the user clicks on <span> (x), close the modal
        span.onclick = function () {
            modal.style.display = "none";
        }
        // When the user clicks anywhere outside of the modal, close it
        window.onclick = function (event) {
            if (event.target == modal) {
                modal.style.display = "none";
            }
        }

        setTimeout(function () {
            try {
                PPN.setToolbarTitle("Payment");
            } catch (e) {
            }
        }, 100);

        var addressLength = 0;
        $scope.cc = {};
        $scope.chkTermsPolicies = false;

        $scope.hideWillPayByCashBtn = true;
        $scope._alertMessage = '';
        $scope.PPNlogo = baseURL + '/WebContent/Assets/images/logo-sm.png';

        $scope.multipleEventsList = groupEventDataService.getEventListData();

        $scope._timer = "10:00";
        var timerSeconds = 600; // 10 mins
        var interval;

        var init = function () {
            $scope.cc = {
                CreditCardNumber: "",
                CardExpirationMonth: "",
                CardExpirationYear: "",
                CardName: "",
                CardCvv2: "",
                TotalAmount: 0,
                OrganizationId: 0,
                BillingAddressId: "",
                EventMetaId: 0
            };
            $scope.eventParams = {};
        }
        init();

        $scope.addressList = [];

        $scope.isCreditCardNumberValid = false;
        $scope._confirmationNumber = {};

        $scope.onSelectedAddressChange = function () {

            if ($scope.cc.BillingAddressId == -1) {
                sharedDataService.resetData();
                sharedDataService.setData($scope.cc);
                $location.path('/billing/address/' + $routeParams.eventMetaId + '/' + $routeParams.autoSingVal + '/' + addressLength + '/' + $routeParams.willPayByCash + '/' + $routeParams.multipleEvents + '/' + $routeParams.attendeesTotalFee);
            }
        }

        $scope.creditCardInfoSliderCloseBtn = function () {
            $location.path('/eventdetail/' + $routeParams.eventMetaId);
        }
        var getAddressList = function (init) {
            API.get("/Profile/GetBillingAddress", { ShowLoader: true }).then(function (data) {
                $scope.addressList = data.Data;
                addressLength = $scope.addressList.length;
                $scope.addressList.push({ Id: -1, Value: "Add New Address" });
                if ($scope.addressList.length == 1) {
                    //  global.slideModalShow('#addressSlider', '.page-header', 'M');
                    $location.path('/billing/address/' + $routeParams.eventMetaId + '/' + $routeParams.autoSingVal + '/' + addressLength + '/' + $routeParams.willPayByCash + '/' + $routeParams.multipleEvents + '/' + $routeParams.attendeesTotalFee);
                }
                if (init) {
                    $scope.cc.BillingAddressId = $scope.addressList[0].Id;
                }
            });
        }
        getAddressList(true);

        $scope._singleFeeForGroupEvent = false;
        $scope._singleFeeForGroupEventTotalAmt = 0;

        var getEventDetail = function () {
            var detailParams = {
                EventMetaId: $routeParams.eventMetaId,
                UserTimezone: GlbUserTimeZoneOffSet,
                OverrideByEventTimeZone: true
            };
            API.getWithParams('/Scheduler/GetEventDetailByIdMobileView', detailParams, { ShowLoader: true }).then(function (result) {
                var args = {};
                args.EventMetaId = result.EventMetaId;
                args.EventTitle = result.EventTitle;
                args.TotalAmount = (result.IsSeriesIndividual === true) ? $routeParams.attendeesTotalFee : result.CheckOutPrice;
                args.StartDate = result.StartDate;
                args.EndDate = result.EndDate;
                args.Location = result.Location;
                args.AutoSignUpForEvent = $routeParams.autoSingVal;
                args.OrganizationLogo = result.OrganizationLogo;
                args.MultipleEvents = result.IsSeriesIndividual;//$routeParams.multipleEvents;
                args.EventMetaIds = ($scope.multipleEventsList.length > 0) ? $scope.multipleEventsList : [];
                
                $scope._singleFeeForGroupEvent = result.SingleFeeForGroupEvent;
                if (result.IsSeriesIndividual && result.SingleFeeForGroupEvent) {
                    args.TotalAmount = result.CheckOutPrice;
                    $scope._singleFeeForGroupEventTotalAmt = result.CheckOutPrice;
                }

                //getAddressList(true);
                $scope.chkTermsPolicies = false;
                $("#tikCCTermsAndPolicy").prop("checked", false);
                if (args && args.MultipleEvents === true) {
                    $scope.cc.EventMetaIds = args.EventMetaIds;
                }
                else {
                    $scope.cc.EventMetaId = args.EventMetaId;
                }
                $scope._discountAmount = 0;
                $scope._couponCode = "";
                $scope.showAddDiscountCoupon = true;

                $scope.eventTitle = args.EventTitle;
                $scope.eventParams = args;
                // Get event fee
                $scope._applyDiscountCoupon(true);

                timerSeconds = 600;
                $scope._timer = "10:00";
                interval = $interval(function () {
                    timerSeconds -= 1;
                    $scope._timer = '0' + parseInt(timerSeconds / 60) + ':' + ((timerSeconds % 60) < 10 ? ('0' + (timerSeconds % 60)) : (timerSeconds % 60));
                }, 999, 600);
            });
        };
        //Payment
        $scope.creditCardPayment = function () {

            if (!$scope.chkTermsPolicies) {
                //$scope._alertMessage = "Please accept terms & policies to proceed.";
                //modal.style.display = "block";
                alert("Please accept terms & policies to proceed.");
                return;
            }

            confirm("Do you want to proceed with the payment?", function (done) {
                if (done) {
                    var autoSignUpForEvent = ($scope.eventParams.AutoSignUpForEvent === 'undefined' || $scope.eventParams.AutoSignUpForEvent === null) ? true : $scope.eventParams.AutoSignUpForEvent;
                    var saveObj = {
                        TotalAmount: ($scope.cc.TotalAmount > 0) ? $scope.cc.TotalAmount : 0,
                        Remarks: "Event sign up",
                        PaymentMethodSystemName: "CreditCard",
                        CardType: "",
                        CardName: $scope.cc.CardName,
                        BillingAddressId: $scope.cc.BillingAddressId,
                        CreditCardNumber: ($scope.isCreditCardNumberValid) ? $scope.cc.CreditCardNumber : "",
                        CardCvv2: $scope.cc.CardCvv2,
                        CardExpirationMonth: $scope.cc.CardExpirationMonth,
                        CardExpirationYear: $scope.cc.CardExpirationYear,
                        AutoSignUpForEvent: autoSignUpForEvent,
                        CouponCode: $scope._couponCode
                    };
                    var saveUrl = "/Scheduler/EventPaymentUpdate";

                    if ($scope.eventParams.MultipleEvents && $scope.eventParams.MultipleEvents == true) {
                        saveObj.EventMetaIds = $scope.cc.EventMetaIds;
                        saveUrl = "/Scheduler/MultipleEventPaymentUpdate";
                    }
                    else {
                        saveObj.EventMetaId = $scope.cc.EventMetaId;
                    }

                    API.post(saveUrl, JSON.stringify(saveObj), { ShowLoader: true }).then(function (data) {
                        sharedDataService.setData(data.Data);
                        $location.path('/payment/success/' + $routeParams.eventMetaId);
                    });
                }

            }, {
                //"title": "Demo Confirm",
                "buttons": {
                    "done": "OK",
                    "cancel": "Cancel"
                }
            });
        }
        $scope.cashOrChequePayment = function () {

            confirm("Do you want to proceed with check or cash payment?", function (done) {
                if (done) {

                    //var autoSignUpForEvent = ($scope.eventParams.AutoSignUpForEvent == 'undefined' || $scope.eventParams.AutoSignUpForEvent === null) ? true : $scope.eventParams.AutoSignUpForEvent;
                    //var saveObj = {
                    //    EventMetaId: $scope.cc.EventMetaId,
                    //    AutoSignUpForEvent: autoSignUpForEvent
                    //};
                    //API.post("/Scheduler/EventPaymentUpdateCashCheque", JSON.stringify(saveObj)).then(function (data) {
                    //    $location.path('/eventdetail/' + $scope.cc.EventMetaId);
                    //});

                    //yes
                    var autoSignUpForEvent = ($scope.eventParams.AutoSignUpForEvent == 'undefined' || $scope.eventParams.AutoSignUpForEvent === null) ? true : $scope.eventParams.AutoSignUpForEvent;
                    var saveObj = {
                        AutoSignUpForEvent: autoSignUpForEvent,
                        CouponCode: $scope._couponCode
                    };
                    var saveUrl = "/Scheduler/EventPaymentUpdateCashCheque";
                    if ($scope.eventParams.MultipleEvents == true) {
                        saveObj.EventMetaIds = $scope.cc.EventMetaIds;
                        saveUrl = "/Scheduler/MultipleEventPaymentUpdateCashCheque";
                    }
                    else {
                        saveObj.EventMetaId = $scope.cc.EventMetaId;
                    }
                    API.post(saveUrl, JSON.stringify(saveObj), { ShowLoader: true }).then(function (data) {
                        $location.path('/eventdetail/' + $routeParams.eventMetaId);
                    });
                }

            }, {
                //"title": "Demo Confirm",
                "buttons": {
                    "done": "OK",
                    "cancel": "Cancel"
                }
            });
        }
        $scope.validYearLookupForCC = CommonLookupService.validYearLookupForCreditCard();

        //Billing Address Lookup section


        var servicesData = sharedDataService.getData();
        if (!global.isEmpty(servicesData)) {
            $scope.cc = servicesData;
        }

        if ($routeParams.eventMetaId && $routeParams.eventMetaId > 0) {
            getEventDetail();
            if ($routeParams.willPayByCash == 1) {
                $scope.hideWillPayByCashBtn = false;
            } else {
                $scope.hideWillPayByCashBtn = true;
            }
        }
        if ($routeParams.attendeesTotalFee) {
            $scope.cc.TotalAmount = $routeParams.attendeesTotalFee;
        }

        //Discount coupon
        $scope._discountAmount = 0;
        $scope.totalAmountBeforeDiscount = 0;
        $scope._couponCode = "";
        $scope.showAddDiscountCoupon = true;

        $scope._applyDiscountCoupon = function (removeCoupon) {

            if (!removeCoupon && !$scope._couponCode) {
                return;
            }

            if (removeCoupon) {
                $scope._couponCode = "";
            }

            var couponCode = $scope._couponCode;
            var eventMetaId = $scope.cc.EventMetaId;
            var eventFeeUrl = "";

            if ($scope.eventParams.MultipleEvents === true) {
                eventMetaId = $scope.cc.EventMetaIds;
                eventFeeUrl = "/Scheduler/GetMultipleEventFee?eventMetaIds=" + eventMetaId.toString() + "&couponCode=" + couponCode;
            }
            else {
                eventFeeUrl = "/Scheduler/GetEventFee/" + eventMetaId + "?couponCode=" + couponCode;
            }

            API.get(eventFeeUrl, { ShowLoader: true }).then(function (data) {
                data = data.Data;
                if (data) {
                    $scope.totalAmountBeforeDiscount = $filter('number')($scope.cc.TotalAmount, 2).replace(',', '');
                    //$scope.cc.TotalAmount = $filter('number')(data.CheckOutPrice, 2).replace(',', '');
                    $scope.cc.TotalAmount = ($scope._singleFeeForGroupEvent === true) ? $scope._singleFeeForGroupEventTotalAmt : $filter('number')(data.CheckOutPrice, 2).replace(',', '');
                    $scope._discountAmount = $filter('number')(data.DiscountAmount, 2).replace(',', '');
                    if (removeCoupon) {
                        $scope.showAddDiscountCoupon = true;
                        $scope._couponCode = "";
                    }
                    else {
                        $scope.showAddDiscountCoupon = false;
                    }
                }

            }, function (data) {
                $scope._couponCode = "";
            });

        };

        $scope.goEventDetailPage = function () {
            $location.path('/eventdetail/' + $routeParams.eventMetaId);
        };
        

    }]);

})(angular.module('MobileViewModule'));