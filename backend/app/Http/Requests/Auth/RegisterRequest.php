<?php

namespace App\Http\Requests\Auth;

use Illuminate\Foundation\Http\FormRequest;

class RegisterRequest extends FormRequest
{
    public function authorize(): bool { return true; }

    public function rules(): array
    {
        return [
            'name'     => 'required|string|min:2|max:100',
            'phone'    => 'required|string|unique:users,phone',
            'password' => 'required|string|min:6|confirmed',
        ];
    }

    public function messages(): array
    {
        return [
            'name.required'     => 'Ismni kiriting',
            'phone.required'    => 'Telefon raqamni kiriting',
            'phone.unique'      => 'Bu telefon raqam allaqachon ro\'yxatdan o\'tgan',
            'password.required' => 'Parolni kiriting',
            'password.min'      => 'Parol kamida 6 ta belgidan iborat bo\'lishi kerak',
            'password.confirmed'=> 'Parollar mos kelmadi',
        ];
    }
}
