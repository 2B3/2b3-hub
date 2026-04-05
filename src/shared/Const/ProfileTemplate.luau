export type Payment = {
	Requested: number,
	ProductId: number,
	Time: number,
}

return table.freeze({
	PaymentRequest = {
		Recived = {},
		AlreadyPay = {},
	},
	TimePlayed = 0,
}) :: {
	PaymentRequest: {
		Recived: { Payment },
		AlreadyPay: { Payment },
	},
	TimePlayed: number,
}
